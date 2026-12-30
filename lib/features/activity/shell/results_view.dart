import 'package:flutter/material.dart';

import '../../../core/local/badges.dart';
import '../../../core/local/level_recorder.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/picture.dart';
import '../activity_info.dart';
import 'round.dart';

/// What a child sees after the last question.
class ResultsView extends StatelessWidget {
  const ResultsView({
    super.key,
    required this.info,
    required this.round,
    required this.outcome,
    required this.onAgain,
    this.onFindLevel,
  });
  final ActivityInfo info;
  final Round round;

  /// Null if every question was skipped, so nothing was saved.
  final RoundOutcome? outcome;
  final VoidCallback onAgain;

  /// Takes the place of [onAgain] while the child's level is not known.
  final VoidCallback? onFindLevel;

  @override
  Widget build(BuildContext context) {
    final result = outcome;
    if (result == null) {
      return PageScroll(
        children: [
          FloSays(
            eyes: FloEyes.open,
            child: Text(
              'You skipped them all, so there are no stars this time. Shall we try another game?',
              textAlign: TextAlign.center,
              style: AppText.body(19, w: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 20),
          ..._buttons(context),
        ],
      );
    }
    final need = passScore(round.counted);
    final stars =
        result.passed
            ? 3
            : round.right * 2 >= round.counted
            ? 2
            : 1;
    final title = switch (stars) {
      3 when round.right == round.counted => 'Perfect!',
      3 => 'Amazing work!',
      2 => 'Great effort!',
      _ => 'Good try!',
    };
    return PageScroll(
      children: [
        AppCard(
          color: info.color,
          child: Column(
            children: [
              StarRow(
                stars: stars,
                color:
                    info.color == AppColors.sun
                        ? AppColors.orange
                        : AppColors.sun,
              ),
              const SizedBox(height: 8),
              Text(title, style: AppText.head(32), textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                'You got ${round.right} out of ${round.counted} right.',
                textAlign: TextAlign.center,
                style: AppText.body(20, w: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              AppTag('+${result.xp} XP', color: AppColors.surface, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final badge in result.badges) ...[
          _NewBadge(badge),
          const SizedBox(height: 14),
        ],
        _NextLevelNote(
          info: info,
          passed: result.passed,
          need: need,
          of: round.counted,
        ),
        if (round.missed.isNotEmpty) ...[
          const SizedBox(height: 14),
          _LookAgain(round.missed),
        ],
        const SizedBox(height: 20),
        ..._buttons(context),
      ],
    );
  }

  List<Widget> _buttons(BuildContext context) => [
    if (onFindLevel case final findLevel?) ...[
      const NoteBox(
        'Want to play this again? Try the assessment first, and you will get '
        'better questions.',
        icon: Icons.flag_rounded,
        color: AppColors.sunLight,
      ),
      const SizedBox(height: 12),
      AppButton(
        'Find my level',
        big: true,
        icon: Icons.play_arrow_rounded,
        onTap: findLevel,
      ),
    ] else
      AppButton(
        'Play again',
        big: true,
        icon: Icons.replay_rounded,
        onTap: onAgain,
      ),
    const SizedBox(height: 10),
    AppButton.outline(
      'More games',
      icon: Icons.apps_rounded,
      onTap: () => Navigator.of(context).pop(),
    ),
  ];
}

class _NewBadge extends StatelessWidget {
  const _NewBadge(this.badge);
  final BadgeInfo badge;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.sunLight,
    child: Row(
      children: [
        Picture(badge.picture, size: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New badge!',
                style: AppText.body(
                  16,
                  color: AppColors.sunDeep,
                  w: FontWeight.w800,
                ),
              ),
              Text(badge.name, style: AppText.head(23)),
              Text(badge.howTo, style: AppText.body(16)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Says how this round helps towards the next level.
class _NextLevelNote extends StatelessWidget {
  const _NextLevelNote({
    required this.info,
    required this.passed,
    required this.need,
    required this.of,
  });
  final ActivityInfo info;
  final bool passed;
  final int need;
  final int of;

  @override
  Widget build(BuildContext context) {
    final next = UserSession.getNextCefrLevel();
    final top = next == UserSession.cefrLevel;
    final progress = UserProgressManager();
    final ready =
        SkillCategory.values.where(progress.isCategoryLeveledUp).length;
    final text =
        !passed
            ? 'Get $need out of $of right to win three stars. You can do it!'
            : top
            ? 'You are on the highest level. Wow!'
            : ready == 0
            ? 'Keep going to reach ${levelName(next)}!'
            : 'You have $ready of 5 skills ready for ${levelName(next)}.';
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppText.body(18, w: FontWeight.w700)),
          if (!top) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in SkillCategory.values)
                  AppTag(
                    skill.childName,
                    icon:
                        progress.isCategoryLeveledUp(skill)
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                    color:
                        progress.isCategoryLeveledUp(skill)
                            ? skillColor(skill)
                            : AppColors.surface,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The right answers of the questions that were missed, to read once more.
class _LookAgain extends StatelessWidget {
  const _LookAgain(this.missed);
  final List<String> missed;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Let's look at these again", style: AppText.head(20)),
        const SizedBox(height: 6),
        for (final answer in missed.take(6))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                SpeakButton(answer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    answer,
                    style: AppText.body(18, w: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
