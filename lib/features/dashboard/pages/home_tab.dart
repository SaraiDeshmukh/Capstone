import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../../core/local/badges.dart';
import '../../../core/local/learner_stats.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/daily_goal_service.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/utils/links.dart';
import '../../../core/widgets/cartoon_hand.dart';
import '../../../core/widgets/picture.dart';
import '../../../shared/widgets/streak_plant.dart';
import '../../activity/activity_info.dart';
import '../../activity/pages/activitiespage.dart';
import '../../assessment/pages/assessmentpage.dart';
import '../widgets/class_card.dart';

/// The first page a child sees: hello, the streak, today's goal, and games.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onOpenTab});

  /// Switches to another page of the bar at the bottom.
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  DailyGoalState? _goal;
  bool _celebrate = false;

  @override
  void initState() {
    super.initState();
    _refresh();
    LearnerStats.instance.touchToday().then(_showBadges);
  }

  Future<void> _refresh() async {
    final goal = await DailyGoalService.loadState();
    if (!mounted) return;
    setState(() => _goal = goal);
    if (goal.isComplete && !goal.celebrated) {
      await DailyGoalService.markCelebrated();
      if (mounted) setState(() => _celebrate = true);
    }
  }

  void _showBadges(List<BadgeInfo> badges) {
    if (!mounted || badges.isEmpty) return;
    showDialog(
      context: context,
      builder:
          (context) => AppDialog(
            title: badges.length == 1 ? 'You won a badge!' : 'You won badges!',
            children: [
              for (final badge in badges)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Picture(badge.picture, size: 64),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(badge.name, style: AppText.head(22)),
                            Text(badge.howTo, style: AppText.body(16)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              AppButton('Yay!', onTap: () => Navigator.pop(context)),
            ],
          ),
    );
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) unawaited(_refresh());
  }

  Future<void> _play(ActivityInfo info) async {
    await openActivity(context, info);
    if (mounted) unawaited(_refresh());
  }

  /// A game from the skill that needs it most, and there the one played least.
  ActivityInfo _suggestion(UserProgressManager progress, LearnerStats stats) {
    final skills = [...SkillCategory.values]..sort((a, b) {
      final ready =
          (progress.isCategoryLeveledUp(a) ? 1 : 0) -
          (progress.isCategoryLeveledUp(b) ? 1 : 0);
      return ready != 0
          ? ready
          : progress.getCategoryAttempts(a) - progress.getCategoryAttempts(b);
    });
    final games =
        Activities.all
            .where(
              (a) => a.skill == skills.first && a != Activities.wordOfTheDay,
            )
            .toList()
          ..sort(
            (a, b) => (stats.games[a.savedName] ?? 0).compareTo(
              stats.games[b.savedName] ?? 0,
            ),
          );
    return games.first;
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();
    final stats = context.watch<LearnerStats>();
    final progress = context.watch<UserProgressManager>();
    final suggestion = _suggestion(progress, stats);
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: PageScroll(
            topSpace: 18,
            children: [
              _HelloCard(name: session.name, xp: stats.xp),
              const SizedBox(height: 16),
              _StreakCard(days: stats.streak, alive: stats.streakAlive),
              const SizedBox(height: 16),
              if (_goal case final goal?) ...[
                _GoalCard(
                  goal: goal,
                  onDifficulty: (d) async {
                    await DailyGoalService.setDifficulty(d);
                    unawaited(_refresh());
                  },
                ),
                const SizedBox(height: 26),
              ],
              const SectionTitle('Jump right in'),
              _JumpCard(
                picture: suggestion.picture,
                color: suggestion.color,
                title: suggestion.title,
                note: 'Play this next!',
                onTap: () => _play(suggestion),
              ),
              _JumpCard(
                picture: 'act_wotd',
                color: AppColors.sun,
                title: 'Word of the Day',
                note:
                    stats.wordDoneToday
                        ? 'Done! A new one comes tomorrow.'
                        : 'A new word is waiting for you.',
                onTap: () => _play(Activities.wordOfTheDay),
              ),
              _JumpCard(
                picture: 'badge_rainbow',
                color: AppColors.leaf,
                title: 'All activities',
                note: '${Activities.all.length} games to play',
                onTap: () => widget.onOpenTab(1),
              ),
              _JumpCard(
                picture: 'badge_target',
                color: AppColors.salmon,
                title:
                    UserSession.assessmentDone
                        ? 'Find my level again'
                        : 'Find my level',
                note: 'Fun activities that show which level fits you.',
                onTap: () => _open(const UnifiedAssessmentStepper()),
              ),
              const SizedBox(height: 14),
              const ClassCard(),
              const SizedBox(height: 16),
              AppCard(
                color: AppColors.sunLight,
                child: Row(
                  children: [
                    const Picture('ui_bulb', size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Read out loud for 10 minutes every day. It makes you a '
                        'super reader!',
                        style: AppText.body(17, w: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: AppTextButton(
                  'For grown-ups: how ReadFlow works',
                  icon: Icons.open_in_new_rounded,
                  onTap: () => openLink(howItWorksUrl),
                ),
              ),
            ],
          ),
        ),
        if (_celebrate)
          Positioned.fill(
            child: _GoalParty(
              onClose: () => setState(() => _celebrate = false),
            ),
          ),
      ],
    );
  }
}

class _HelloCard extends StatelessWidget {
  const _HelloCard({required this.name, required this.xp});
  final String name;
  final int xp;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.sky,
    padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
    child: Row(
      children: [
        const ExcludeSemantics(child: CartoonHand(size: 96)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${name.isEmpty ? 'reader' : name}!',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.head(32),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  AppTag(
                    levelName(UserSession.cefrLevel),
                    color: levelColor(UserSession.cefrLevel),
                    size: 17,
                  ),
                  AppTag(
                    '$xp XP',
                    icon: Icons.star_rounded,
                    color: AppColors.surface,
                    size: 17,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.days, required this.alive});
  final int days;
  final bool alive;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return AppCard(
      child: Row(
        children: [
          ExcludeSemantics(child: StreakPlant(streak: days, isAlive: true)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  days == 1 ? '1 day' : '$days days in a row',
                  style: AppText.head(24),
                ),
                Text(
                  days > 1
                      ? 'Your plant is growing. Come back tomorrow!'
                      : alive
                      ? 'Come every day and watch your plant grow.'
                      : "Welcome back! Let's grow a new plant.",
                  style: AppText.body(16, color: AppColors.inkSub),
                ),
                const SizedBox(height: 10),
                // The last seven days, today on the right.
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var back = 6; back >= 0; back--)
                        Expanded(
                          child: Center(
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 32),
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    back < days
                                        ? AppColors.leaf
                                        : AppColors.creamSoft,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.ink,
                                  width: back == 0 ? 3 : 1.5,
                                ),
                              ),
                              child: Text(
                                names[now
                                        .subtract(Duration(days: back))
                                        .weekday -
                                    1],
                                style: AppText.fine(
                                  14,
                                  color: AppColors.ink,
                                  w: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onDifficulty});
  final DailyGoalState goal;
  final ValueChanged<GoalDifficulty> onDifficulty;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Picture('badge_target', size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                goal.isComplete ? 'Goal done! Hooray!' : "Today's goal",
                style: AppText.head(24),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _line(
          'Games finished',
          goal.activitiesCompleted,
          goal.difficulty.games,
          goal.activityFraction,
          AppColors.leaf,
        ),
        const SizedBox(height: 12),
        _line(
          'Minutes of reading',
          goal.minutesRead,
          goal.difficulty.minutes,
          goal.readingFraction,
          AppColors.sky,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final (i, d) in GoalDifficulty.values.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Pressable(
                  label:
                      '${d.label} goal: ${d.games} games and '
                      '${d.minutes} minutes',
                  selected: d == goal.difficulty,
                  onTap: () => onDifficulty(d),
                  builder:
                      (_, pressed) => PopBox(
                        pressed: pressed,
                        depth: 3,
                        radius: AppRadius.full,
                        minHeight: 46,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        color:
                            d == goal.difficulty
                                ? AppColors.sun
                                : AppColors.surface,
                        child: Center(
                          heightFactor: 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              d.label,
                              style: AppText.body(16, w: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _line(String label, int done, int of, double part, Color color) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: AppText.body(17, w: FontWeight.w700)),
              ),
              Text('$done of $of', style: AppText.body(17, w: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          AppProgressBar(fraction: part, color: color, height: 18),
        ],
      );
}

class _JumpCard extends StatelessWidget {
  const _JumpCard({
    required this.picture,
    required this.color,
    required this.title,
    required this.note,
    required this.onTap,
  });
  final String picture;
  final Color color;
  final String title;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      color: color,
      label: '$title. $note',
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Picture(picture, size: 50),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.head(21)),
                Text(note, style: AppText.body(16, w: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(
            Icons.play_circle_fill_rounded,
            size: 40,
            color: AppColors.ink,
          ),
        ],
      ),
    ),
  );
}

/// Confetti for reaching the daily goal.
class _GoalParty extends StatelessWidget {
  const _GoalParty({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0x99322C21),
    child: Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Lottie.asset(
              'assets/confetti.json',
              repeat: false,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Center(
          child: AppDialog(
            title: "You reached today's goal!",
            children: [
              const Center(child: Picture('ui_party', size: 110)),
              const SizedBox(height: 12),
              Text(
                'Give yourself a big clap. See you tomorrow for a new one!',
                textAlign: TextAlign.center,
                style: AppText.body(18),
              ),
              const SizedBox(height: 18),
              AppButton('Hooray!', onTap: onClose),
            ],
          ),
        ),
      ],
    ),
  );
}
