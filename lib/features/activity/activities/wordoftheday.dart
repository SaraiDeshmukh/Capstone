import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/learner_stats.dart';
import '../../../core/local/level_recorder.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/model/cefr_data.dart';
import '../activity_info.dart';

/// The word for [day]. Everyone on Levels 1 and 2 gets the same one, and so
/// does everyone above.
DailyWord wordFor(DateTime day, {required bool hard}) {
  final words = dailyWords.where((w) => w.hard == hard).toList();
  final number =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return words[number % words.length];
}

class WordOfTheDayPage extends StatefulWidget {
  const WordOfTheDayPage({super.key});

  @override
  State<WordOfTheDayPage> createState() => _WordOfTheDayPageState();
}

class _WordOfTheDayPageState extends State<WordOfTheDayPage> {
  static const _firstTryXp = 25;
  static const _laterXp = 10;

  final DateTime _today = DateTime.now();
  final bool _hard = !isEasyLevel(UserSession.cefrLevel);
  late final DailyWord _word = wordFor(_today, hard: _hard);
  late final List<String> _meanings = _quizOptions();
  final Set<String> _wrong = {};
  RoundOutcome? _outcome;
  bool _saving = false;

  List<String> _quizOptions() {
    final random = Random(_today.day);
    final others =
        dailyWords
            .where((w) => w.hard == _hard && w.word != _word.word)
            .map((w) => w.meaning)
            .toList()
          ..shuffle(random);
    return [_word.meaning, ...others.take(2)]..shuffle(random);
  }

  @override
  void dispose() {
    Speaker.instance.stop();
    super.dispose();
  }

  Future<void> _answer(String meaning) async {
    if (_saving) return;
    if (meaning != _word.meaning) {
      setState(() => _wrong.add(meaning));
      return;
    }
    _saving = true;
    LearnerStats.instance.finishTodaysWord();
    final outcome = await saveRound(
      activity: Activities.wordOfTheDay.savedName,
      category: Activities.wordOfTheDay.skill,
      correct: 1,
      total: 1,
      maxXp: _wrong.isEmpty ? _firstTryXp : _laterXp,
      seconds: 60,
    );
    if (mounted) setState(() => _outcome = outcome);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LearnerStats>();
    final done = LearnerStats.instance.wordDoneToday;
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: const PageHeader('Word of the Day'),
      body: PageScroll(
        children: [
          _wordCard(),
          const SizedBox(height: 18),
          if (!done)
            _quiz()
          else ...[
            FloSays(
              color: AppColors.leafLight,
              child: Column(
                children: [
                  Text(
                    _outcome == null
                        ? "You already have today's word!"
                        : 'Yes! That word is yours now.',
                    textAlign: TextAlign.center,
                    style: AppText.head(23),
                  ),
                  if (_outcome case final outcome?) ...[
                    const SizedBox(height: 8),
                    AppTag(
                      '+${outcome.xp} XP',
                      color: AppColors.surface,
                      size: 18,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Come back tomorrow for a new one.',
                    textAlign: TextAlign.center,
                    style: AppText.body(18),
                  ),
                ],
              ),
            ),
            for (final badge in _outcome?.badges ?? const []) ...[
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.sunLight,
                child: Row(
                  children: [
                    Picture(badge.picture, size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'New badge: ${badge.name}!',
                        style: AppText.head(21),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 28),
          const SectionTitle('Words from the last few days'),
          for (var back = 1; back <= 5; back++) ...[
            _oldWord(
              wordFor(
                DateTime(_today.year, _today.month, _today.day - back),
                hard: _hard,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _wordCard() => AppCard(
    color: AppColors.sun,
    child: Column(
      children: [
        if (Picture.exists(_word.word))
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Picture(_word.word, size: 128),
          ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(_word.word, style: AppText.head(50)),
        ),
        const SizedBox(height: 10),
        SpeakButton(
          _word.word,
          size: 60,
          color: AppColors.surface,
          label: 'Hear the word',
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What it means',
                style: AppText.body(16, w: FontWeight.w800),
              ),
              Text(_word.meaning, style: AppText.passage(23)),
              const SizedBox(height: 12),
              Text(
                'How to use it',
                style: AppText.body(16, w: FontWeight.w800),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(_word.example, style: AppText.passage(23)),
                  ),
                  const SizedBox(width: 8),
                  SpeakButton('${_word.meaning}. ${_word.example}'),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _quiz() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(
        'Quick question',
        note:
            _wrong.isEmpty
                ? 'Get it right first time for $_firstTryXp XP!'
                : 'Look at the word card and try again.',
      ),
      AppCard(
        color: AppColors.lilacLight,
        child: Text(
          'What does “${_word.word}” mean?',
          style: AppText.passage(23, w: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 14),
      for (final meaning in _meanings) ...[
        Opacity(
          opacity: _wrong.contains(meaning) ? 0.5 : 1,
          child: AppCard(
            label: meaning,
            radius: AppRadius.md,
            color:
                _wrong.contains(meaning)
                    ? AppColors.orangeLight
                    : AppColors.surface,
            onTap: _wrong.contains(meaning) ? null : () => _answer(meaning),
            child: Text(meaning, style: AppText.body(20, w: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );

  Widget _oldWord(DailyWord word) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Picture(
          word.word,
          size: 52,
          fallback: const Icon(
            Icons.auto_awesome_rounded,
            size: 40,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(word.word, style: AppText.head(20)),
              Text(word.meaning, style: AppText.body(16)),
            ],
          ),
        ),
        SpeakButton('${word.word}. ${word.meaning}'),
      ],
    ),
  );
}
