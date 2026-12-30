import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/learner_stats.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/speaker.dart';
import '../../../core/services/speech/voice_recorder.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/utils/string_similarity.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/picture.dart';
import '../../../core/widgets/voice_panel.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../../activity/activities/storysnippets.dart';
import '../../activity/shell/question_parts.dart';
import '../../activity/shell/round.dart';
import '../../activity/shell/spelling_board.dart';
import '../../activity/shell/word_order.dart';
import '../assessment_score.dart';

/// "Find my level".
class UnifiedAssessmentStepper extends StatefulWidget {
  const UnifiedAssessmentStepper({super.key});

  @override
  State<UnifiedAssessmentStepper> createState() =>
      _UnifiedAssessmentStepperState();
}

enum _Stage { welcome, partIntro, task, result }

class _UnifiedAssessmentStepperState extends State<UnifiedAssessmentStepper> {
  _Stage _stage = _Stage.welcome;
  AssessmentScore _score = AssessmentScore();
  bool _canResume = false;
  String? _level;

  late List<CEFRActivity> _reading;
  late List<CEFRActivity> _stories;
  late List<SpellingTask> _spelling;
  late List<JumbleTask> _orders;

  static String get _key => 'assessmentSaved_${UserSession.uid ?? 'guest'}';

  @override
  void initState() {
    super.initState();
    _pickTasks();
    _lookForSaved();
  }

  /// True from the moment this page closes. The page below it may be talking by
  /// the time this one is gone.
  bool _closed = false;

  @override
  void dispose() {
    if (!_closed) Speaker.instance.stop();
    super.dispose();
  }

  void _pickTasks() {
    final random = Random();
    T one<T>(List<T> all, String level, String Function(T) levelOf) {
      final fitting = all.where((t) => levelOf(t) == level).toList();
      return fitting[random.nextInt(fitting.length)];
    }

    _reading = [
      for (final l in kLevels) one(cefrActivities, l, (t) => t.level),
    ];
    _stories = [
      for (final (i, l) in kLevels.indexed)
        one(
          cefrActivities.where((t) => t != _reading[i]).toList(),
          l,
          (t) => t.level,
        ),
    ];
    _spelling = [
      for (final l in kLevels) one(spellingTasks, l, (t) => t.level),
    ];
    _orders = [for (final l in kLevels) one(jumbleTasks, l, (t) => t.level)];
  }

  // ─── Coming back later ─────────────────────────────────────────────────────

  Future<void> _lookForSaved() async {
    final prefs = await SharedPreferences.getInstance();
    // Left over from an older version, which reopened finished results.
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('assessment_')) await prefs.remove(key);
    }
    final saved = prefs.getString(_key);
    if (saved == null || !mounted) return;
    final score = AssessmentScore.fromJson(jsonDecode(saved));
    if (score.finished) {
      await prefs.remove(_key);
      return;
    }
    setState(() {
      _score = score;
      _canResume = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_score.toJson()));
  }

  Future<void> _forget() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  // ─── Moving on ─────────────────────────────────────────────────────────────

  void _begin({required bool fresh}) {
    if (fresh) {
      _score = AssessmentScore();
      _pickTasks();
      _forget();
    }
    setState(() => _stage = _Stage.partIntro);
  }

  void _answered(double share) => _move(() => _score.add(share));

  Future<void> _move(VoidCallback change) async {
    final before = _score.part;
    Speaker.instance.stop();
    setState(() {
      change();
      if (_score.part != before) _stage = _Stage.partIntro;
    });
    if (!_score.finished) return _save();

    await _forget();
    final level = _score.level;
    await UserSession.setCefrLevel(level);
    await UserSession.setAssessmentDone();
    await LearnerStats.instance.levelChanged();
    if (!mounted) return;
    setState(() {
      _level = level;
      _stage = _Stage.result;
    });
  }

  Future<void> _leave() async {
    if (_stage == _Stage.task || _stage == _Stage.partIntro) {
      final stop = await askYesNo(
        context,
        title: 'Take a break?',
        message: 'You can carry on later from this very spot.',
        yes: 'Take a break',
        no: 'Keep going',
      );
      if (!stop || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  // ─── Screens ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _stage == _Stage.welcome || _stage == _Stage.result,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) {
        _leave();
        return;
      }
      _closed = true;
      Speaker.instance.stop();
    },
    child: Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader('Find my level', onBack: _leave),
      body: switch (_stage) {
        _Stage.welcome => _welcome(),
        // The last part has just ended and the level is being saved.
        _ when _score.finished && _level == null => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        _Stage.partIntro => _withProgress(_partIntro()),
        _Stage.task => _withProgress(_task()),
        _Stage.result => _result(),
      },
    ),
  );

  /// The bar stays at the top while the tasks change below it.
  Widget _withProgress(Widget page) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: PageWidth(
          child: AppProgressBar(
            fraction: _score.progress,
            color: AppColors.salmon,
          ),
        ),
      ),
      Expanded(child: page),
    ],
  );

  Widget _welcome() => PageScroll(
    children: [
      AppCard(
        color: AppColors.salmon,
        child: FloSays(
          child: Column(
            children: [
              Text(
                FloLines.levelWelcome,
                textAlign: TextAlign.center,
                style: AppText.body(22, w: FontWeight.w800, height: 1.35),
              ),
              const SizedBox(height: 10),
              const SpeakButton(FloLines.levelWelcome, auto: true),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      for (final part in AssessmentPart.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Picture(part.picture, size: 46),
              const SizedBox(width: 14),
              Expanded(child: Text(part.title, style: AppText.head(20))),
            ],
          ),
        ),
      const SizedBox(height: 12),
      if (_canResume) ...[
        AppButton(
          'Carry on where I stopped',
          big: true,
          icon: Icons.play_arrow_rounded,
          onTap: () => _begin(fresh: false),
        ),
        const SizedBox(height: 10),
        AppButton.outline(
          'Start again',
          icon: Icons.replay_rounded,
          onTap: () => _begin(fresh: true),
        ),
      ] else
        AppButton(
          "I'm ready!",
          big: true,
          icon: Icons.play_arrow_rounded,
          onTap: () => _begin(fresh: true),
        ),
      const SizedBox(height: 14),
      Text(
        'It takes about 8 minutes. You can stop and come back.',
        textAlign: TextAlign.center,
        style: AppText.body(16, color: AppColors.inkSub),
      ),
    ],
  );

  Widget _partIntro() {
    final part = _score.current;
    return PageScroll(
      topSpace: 8,
      children: [
        Text(
          'Part ${_score.part + 1} of ${AssessmentPart.values.length}',
          textAlign: TextAlign.center,
          style: AppText.body(18, w: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        Center(child: Picture(part.picture, size: 120)),
        const SizedBox(height: 14),
        Text(part.title, textAlign: TextAlign.center, style: AppText.head(32)),
        const SizedBox(height: 8),
        Text(
          part.intro,
          textAlign: TextAlign.center,
          style: AppText.body(20, w: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Center(child: SpeakButton(part.intro, auto: true)),
        const SizedBox(height: 22),
        AppButton(
          'Go!',
          big: true,
          icon: Icons.play_arrow_rounded,
          onTap: () => setState(() => _stage = _Stage.task),
        ),
        if (part == AssessmentPart.read) ...[
          const SizedBox(height: 6),
          Center(
            child: AppTextButton(
              "I don't have a microphone",
              onTap: () => _move(_score.skipPart),
            ),
          ),
        ],
      ],
    );
  }

  static const _cheers = [
    "Here's an easy one to start with.",
    'Keep going!',
    "You're doing so well!",
    'These get trickier. Just try!',
    'Wow, look how far you are!',
    'The last one of this kind!',
  ];

  Widget _task() {
    final i = _score.index;
    return PageScroll(
      // A new page for every task, so it always starts at the top.
      key: ValueKey('${_score.part}-$i'),
      topSpace: 8,
      children: [
        Text(
          _cheers[i],
          textAlign: TextAlign.center,
          style: AppText.body(18, w: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        switch (_score.current) {
          AssessmentPart.read => _ReadTask(
            _reading[i].passage,
            onDone: _answered,
          ),
          AssessmentPart.story => StoryQuestion(
            item: _stories[i],
            answered: false,
            onAnswer: (ok) => _answered(ok ? 1 : 0),
          ),
          AssessmentPart.spell => _SpellTask(_spelling[i], onDone: _answered),
          AssessmentPart.order => _OrderTask(_orders[i], onDone: _answered),
        },
        const SizedBox(height: 14),
        if (_score.current != AssessmentPart.read)
          Center(
            child: AppTextButton(
              "I don't know this one",
              onTap: () => _answered(0),
            ),
          ),
      ],
    );
  }

  Widget _result() => Stack(
    children: [
      PageScroll(
        children: [
          AppCard(
            color: levelColor(_level!),
            child: Column(
              children: [
                const Picture('badge_trophy', size: 110),
                const SizedBox(height: 8),
                Text(
                  'Hooray, you did it!',
                  textAlign: TextAlign.center,
                  style: AppText.head(28),
                ),
                const SizedBox(height: 10),
                Text('Your level is', style: AppText.body(18)),
                Text(levelName(_level!), style: AppText.head(56)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FloSays(
            child: Text(
              _level == kLevels.last
                  ? 'That is the highest level! All the games are just '
                      'right for you now.'
                  : 'All the games are just right for you now. Play them '
                      'to move up!',
              textAlign: TextAlign.center,
              style: AppText.body(19, w: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            "Let's play!",
            big: true,
            icon: Icons.play_arrow_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 14),
          Text(
            'For grown-ups: this is CEFR level $_level. '
            '${levelMeaning(_level!)}.',
            textAlign: TextAlign.center,
            style: AppText.fine(15),
          ),
        ],
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: Lottie.asset(
            'assets/confetti.json',
            repeat: false,
            fit: BoxFit.cover,
          ),
        ),
      ),
    ],
  );
}

/// Read one sentence out loud. There is no right or wrong on the screen, only
/// "again" and "next".
class _ReadTask extends StatefulWidget {
  const _ReadTask(this.text, {required this.onDone});
  final String text;
  final ValueChanged<double> onDone;

  @override
  State<_ReadTask> createState() => _ReadTaskState();
}

class _ReadTaskState extends State<_ReadTask> {
  late final VoiceRecorder _voice = VoiceRecorder(
    onChanged: () {
      if (mounted) setState(() {});
    },
    onFinished: (text) {
      if (mounted) setState(() => _said = text);
    },
  );
  String? _said;

  @override
  void dispose() {
    _voice.dispose();
    super.dispose();
  }

  double get _share {
    final target = speechWords(widget.text);
    if (target.isEmpty) return 0;
    return countFuzzyMatches(target, speechWords(_said ?? '')) / target.length;
  }

  @override
  Widget build(BuildContext context) {
    final ready = _said != null && !_voice.isActive;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: 'Read this out loud.',
          speaker: false,
          child: Text(widget.text, style: AppText.passage(27)),
        ),
        const SizedBox(height: 20),
        if (ready) ...[
          const NoteBox(
            'I heard you! Tap Next, or read it again.',
            icon: Icons.hearing_rounded,
            color: AppColors.leafLight,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton.outline(
                  'Again',
                  icon: Icons.replay_rounded,
                  onTap: () => setState(() => _said = null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  'Next',
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => widget.onDone(_share),
                ),
              ),
            ],
          ),
        ] else ...[
          VoicePanel(
            recorder: _voice,
            prompt: 'Tap the mic, then read.',
            color: AppColors.lilacDeep,
            onStart: _voice.start,
          ),
          if (!_voice.isActive)
            Center(
              child: AppTextButton(
                'This is too tricky for me',
                onTap: () => widget.onDone(0),
              ),
            ),
        ],
      ],
    );
  }
}

class _SpellTask extends StatefulWidget {
  const _SpellTask(this.task, {required this.onDone});
  final SpellingTask task;
  final ValueChanged<double> onDone;

  @override
  State<_SpellTask> createState() => _SpellTaskState();
}

class _SpellTaskState extends State<_SpellTask> {
  late final _tray = letterTray(widget.task.missingLetters, Random());
  late final Round _round = Round(1)
    ..addListener(() => widget.onDone(_round.mark!.ok ? 1 : 0));

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final word = task.gappedWord;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: FloLines.missingLetters,
          say: [FloLines.missingLetters, task.fullSentence],
          child: Row(
            children: [
              if (isEasyLevel(task.level) && Picture.exists(task.answer)) ...[
                Picture(task.answer, size: 92),
                const SizedBox(width: 14),
              ],
              Expanded(child: Text(task.prompt, style: AppText.passage(25))),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpellingBoard(
          answer: task.answer,
          fixed: {
            for (var i = 0; i < word.length; i++)
              if (word[i] != '_') i,
          },
          tray: _tray,
          round: _round,
          say: task.fullSentence,
        ),
      ],
    );
  }
}

class _OrderTask extends StatelessWidget {
  const _OrderTask(this.task, {required this.onDone});
  final JumbleTask task;
  final ValueChanged<double> onDone;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const WordOrderTask(),
      const SizedBox(height: 14),
      WordOrderBoard(
        words: task.correctOrder,
        answered: false,
        onCheck: (sentence) {
          final right = task.correctOrder;
          final made = sentence.split(' ');
          final same =
              [
                for (var i = 0; i < right.length; i++)
                  if (made[i] == right[i]) i,
              ].length;
          onDone(same / right.length);
        },
      ),
    ],
  );
}
