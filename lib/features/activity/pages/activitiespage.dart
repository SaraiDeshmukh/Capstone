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

/// All the games, sorted by skill.
class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key, this.showBack = true});
  final bool showBack;

  static const _skills = [
    SkillCategory.ReadingFluency,
    SkillCategory.Comprehension,
    SkillCategory.Vocabulary,
    SkillCategory.Spelling,
    SkillCategory.Grammar,
  ];

  @override
  Widget build(BuildContext context) {
    context.watch<UserSession>();
    context.watch<LearnerStats>();
    final progress = context.watch<UserProgressManager>();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader(
        'Activities',
        showBack: showBack,
        trailing: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: AppTag(
            levelName(UserSession.cefrLevel),
            color: levelColor(UserSession.cefrLevel),
          ),
        ),
      ),
      body: PageScroll(
        max: 860,
        children: [
          for (final skill in _skills) ...[
            SectionTitle(
              skill.childName,
              trailing:
                  progress.isCategoryLeveledUp(skill)
                      ? const AppTag(
                        'Ready!',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.leaf,
                      )
                      : null,
            ),
            _Grid(Activities.all.where((a) => a.skill == skill).toList()),
            const SizedBox(height: 26),
          ],
        ],
      ),
    );
  }
}

/// Two cards side by side on a phone, three on anything wider. A card that
/// would be alone in its row gets the whole width.
class _Grid extends StatelessWidget {
  const _Grid(this.games);
  final List<ActivityInfo> games;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final columns = box.maxWidth < 540 ? 2 : 3;
      const gap = 12.0;
      return Column(
        children: [
          for (var i = 0; i < games.length; i += columns)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child:
                  i == games.length - 1
                      ? _GameCard(games[i], wide: true)
                      : EqualRow(
                        gap: gap,
                        children: [
                          for (final game in games.skip(i).take(columns))
                            _GameCard(game),
                        ],
                      ),
            ),
        ],
      );
    },
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard(this.info, {this.wide = false});
  final ActivityInfo info;

  /// Picture beside the text instead of above it.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final stats = LearnerStats.instance;
    final played = stats.games[info.savedName] ?? 0;
    final daily = info == Activities.wordOfTheDay;
    final note =
        daily
            ? (stats.wordDoneToday ? 'Done today' : 'New today!')
            : played == 0
            ? 'New!'
            : 'Played $played ${played == 1 ? 'time' : 'times'}';
    final picture = Container(
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Picture(info.picture, size: 62),
    );
    return Pressable(
      label: '${info.title}${info.title.endsWith('?') ? '' : '.'} $note',
      onTap: () => openActivity(context, info),
      builder:
          (_, pressed) => PopBox(
            color: info.color,
            depth: 5,
            pressed: pressed,
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
            child:
                wide
                    ? Row(
                      children: [
                        const SizedBox(width: 4),
                        picture,
                        const SizedBox(width: 18),
                        Expanded(child: _text(note, TextAlign.start)),
                      ],
                    )
                    : Column(
                      children: [
                        picture,
                        const SizedBox(height: 10),
                        _text(note, TextAlign.center),
                      ],
                    ),
          ),
    );
  }

  Widget _text(String note, TextAlign align) => Column(
    crossAxisAlignment:
        align == TextAlign.start
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
    children: [
      Text(info.title, textAlign: align, style: AppText.head(18)),
      const SizedBox(height: 4),
      Text(note, textAlign: align, style: AppText.body(16, w: FontWeight.w700)),
    ],
  );
}
