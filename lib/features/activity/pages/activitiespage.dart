import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/learner_stats.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/local/user_session.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/picture.dart';
import '../activity_info.dart';
import '../activities/fillintheblanks.dart';
import '../activities/flashcard.dart';
import '../activities/jumbledspelling.dart';
import '../activities/matchword.dart';
import '../activities/punctuation.dart';
import '../activities/readwithme.dart';
import '../activities/sentencefix.dart';
import '../activities/storysnippets.dart';
import '../activities/synonymantonymitems.dart';
import '../activities/tonguetwister.dart';
import '../activities/truefalse.dart';
import '../activities/verbhero.dart';
import '../activities/whatnext.dart';
import '../activities/wordjumble.dart';
import '../activities/wordoftheday.dart';

/// Opens a game.
Future<void> openActivity(BuildContext context, ActivityInfo info) =>
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => activityPage(info)),
    );

Widget activityPage(ActivityInfo info) => switch (info) {
  Activities.readWithMe => const ReadWithMePage(),
  Activities.tongueTwisters => const TongueTwisterChallenge(),
  Activities.punctuation => const PunctuationExpressionPage(),
  Activities.storySnippets => const StorySnippetsPage(),
  Activities.trueFalse => const TrueFalsePage(),
  Activities.whatNext => const WhatHappensNextPage(),
  Activities.flashcards => const FlashcardExplorer(),
  Activities.synonyms => const SynAntMatchPage(),
  Activities.matchWord => const MatchTheWordPage(),
  Activities.fillBlanks => const SpellingGamePage(),
  Activities.jumbledSpelling => const JumbledSpellingPage(),
  Activities.wordJumble => const WordJumbleExpandedPage(),
  Activities.fixSentence => const FixTheSentencePage(),
  Activities.verbHero => const VerbHeroPage(),
  _ => const WordOfTheDayPage(),
};

/// All the games in one list, sorted by skill.
class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key, this.showBack = true});
  final bool showBack;

  static const _sections = [
    (
      SkillCategory.Comprehension,
      [Activities.storySnippets, Activities.trueFalse, Activities.whatNext],
    ),
    (
      SkillCategory.Vocabulary,
      [Activities.flashcards, Activities.wordOfTheDay, Activities.synonyms],
    ),
    (
      SkillCategory.ReadingFluency,
      [
        Activities.readWithMe,
        Activities.punctuation,
        Activities.tongueTwisters,
      ],
    ),
    (
      SkillCategory.Spelling,
      [Activities.fillBlanks, Activities.matchWord, Activities.jumbledSpelling],
    ),
    (
      SkillCategory.Grammar,
      [Activities.wordJumble, Activities.fixSentence, Activities.verbHero],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    context.watch<UserSession>();
    context.watch<LearnerStats>();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader(
        'Activities',
        showBack: showBack,
        trailing: const _QuestChip(),
        belowHeight: 84,
        below: const _LevelCard(),
      ),
      body: PageScroll(
        topSpace: 4,
        children: [
          for (final (skill, games) in _sections) ...[
            _SkillPill(skill),
            for (final game in games) _GameCard(game),
          ],
        ],
      ),
    );
  }
}

class _QuestChip extends StatelessWidget {
  const _QuestChip();

  // Flat, because it is a sign and not a button.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: AppColors.ink, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Picture('act_wotd', size: 26),
        const SizedBox(width: 6),
        Text('Pick a quest', style: AppText.body(16, w: FontWeight.w800)),
      ],
    ),
  );
}

class _LevelCard extends StatelessWidget {
  const _LevelCard();

  @override
  Widget build(BuildContext context) => PageWidth(
    child: Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: PopBox(
          color: AppColors.primary,
          radius: AppRadius.xl,
          depth: 5,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your level',
                style: AppText.body(
                  17,
                  color: Colors.white,
                  w: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${levelNumber(UserSession.cefrLevel)}',
                style: AppText.head(34, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The name of a skill above its games.
class _SkillPill extends StatelessWidget {
  const _SkillPill(this.skill);
  final SkillCategory skill;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        header: true,
        child: PopBox(
          color: skillColor(skill),
          radius: AppRadius.full,
          depth: 4,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Text(skill.childName, style: AppText.head(20)),
        ),
      ),
    ),
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard(this.info);
  final ActivityInfo info;

  @override
  Widget build(BuildContext context) {
    final played =
        info == Activities.wordOfTheDay
            ? LearnerStats.instance.dailyWords
            : LearnerStats.instance.games[info.savedName] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Pressable(
        label:
            '${info.title}. ${info.about}'
            '${played == 0 ? '' : ' Played $played ${played == 1 ? 'time' : 'times'}.'}',
        onTap: () => openActivity(context, info),
        builder:
            (_, pressed) => Stack(
              clipBehavior: Clip.none,
              children: [
                PopBox(
                  radius: AppRadius.xl,
                  depth: 5,
                  pressed: pressed,
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      _logo(),
                      const SizedBox(width: 10),
                      Expanded(child: _words()),
                      const SizedBox(width: 8),
                      _arrow(done: played > 0),
                    ],
                  ),
                ),
                if (played > 0)
                  Positioned(
                    top: -8,
                    right: 12,
                    child: _tag('${played}x', AppColors.leaf),
                  ),
              ],
            ),
      ),
    );
  }

  Widget _logo() => PopBox(
    radius: AppRadius.md,
    depth: 3,
    padding: const EdgeInsets.all(5),
    child: Picture(info.picture, size: 58),
  );

  Widget _words() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(info.title, style: AppText.head(20)),
      const SizedBox(height: 2),
      Text(info.about, style: AppText.body(16, color: AppColors.inkSub)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 5,
        runSpacing: 6,
        children: [
          _tag(
            '${info.minutes} min',
            AppColors.creamSoft,
            icon: Icons.schedule_rounded,
          ),
          _tag('+${info.maxXp} XP', AppColors.sun),
        ],
      ),
    ],
  );

  Widget _arrow({required bool done}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (info == Activities.tongueTwisters) ...[
        _tag('HOT', AppColors.salmon),
        const SizedBox(height: 10),
      ],
      PopBox(
        color: done ? AppColors.leafDeep : AppColors.primary,
        radius: AppRadius.full,
        depth: 3,
        padding: const EdgeInsets.all(8),
        child: Icon(
          done ? Icons.check_rounded : Icons.arrow_forward_rounded,
          size: 24,
          color: Colors.white,
        ),
      ),
    ],
  );

  static Widget _tag(String text, Color color, {IconData? icon}) => Container(
    padding: EdgeInsets.fromLTRB(icon == null ? 9 : 6, 2, 9, 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: AppColors.ink, width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 17, color: AppColors.ink),
          const SizedBox(width: 3),
        ],
        Text(text, style: AppText.body(16, w: FontWeight.w800, height: 1.3)),
      ],
    ),
  );
}
