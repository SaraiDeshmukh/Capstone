import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/badges.dart';
import '../../../core/local/learner_stats.dart';
import '../../../core/theme/ds.dart';
import '../../../core/widgets/picture.dart';

/// Every badge: the ones a child has, and how far they are with the others.
class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key, this.showBack = true});
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<LearnerStats>();
    final mine = kBadges.where((b) => b.earnedBy(stats)).toList();
    final toWin =
        kBadges.where((b) => !b.earnedBy(stats)).toList()
          ..sort((a, b) => _part(b, stats).compareTo(_part(a, stats)));
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader('My badges', showBack: showBack),
      body: PageScroll(
        max: 860,
        children: [
          AppCard(
            color: AppColors.sun,
            child: Row(
              children: [
                const Picture('badge_trophy', size: 76),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${mine.length} of ${kBadges.length}',
                        style: AppText.head(36),
                      ),
                      Text(
                        mine.isEmpty
                            ? 'Finish a game to win your first badge!'
                            : 'You are a badge collector!',
                        style: AppText.body(18, w: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (mine.isNotEmpty) ...[
            const SectionTitle('Badges you have won'),
            _BadgeGrid(mine, stats),
            const SizedBox(height: 26),
          ],
          if (toWin.isNotEmpty) ...[
            const SectionTitle('Badges to win'),
            _BadgeGrid(toWin, stats),
          ],
        ],
      ),
    );
  }

  static double _part(BadgeInfo badge, LearnerStats stats) =>
      min(badge.progress(stats), badge.goal) / badge.goal;
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid(this.badges, this.stats);
  final List<BadgeInfo> badges;
  final LearnerStats stats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final columns = box.maxWidth < 540 ? 2 : 4;
      const gap = 12.0;
      return Column(
        children: [
          for (var i = 0; i < badges.length; i += columns)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child: EqualRow(
                gap: gap,
                children: [
                  for (var c = 0; c < columns; c++)
                    i + c < badges.length
                        ? _BadgeCard(badges[i + c], stats)
                        : const SizedBox.shrink(),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard(this.badge, this.stats);
  final BadgeInfo badge;
  final LearnerStats stats;

  @override
  Widget build(BuildContext context) {
    final won = badge.earnedBy(stats);
    final done = min(badge.progress(stats), badge.goal);
    return MergeSemantics(
      child: PopBox(
        color: won ? AppColors.sunLight : AppColors.surface,
        depth: won ? 5 : 0,
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: won ? AppColors.sun : AppColors.creamSoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child:
                  won
                      ? Picture(badge.picture, size: 58)
                      : Opacity(
                        opacity: 0.55,
                        child: ColorFiltered(
                          // Grey until it is won.
                          colorFilter: const ColorFilter.matrix([
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0.33,
                            0.33,
                            0.33,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
                          child: Picture(badge.picture, size: 58),
                        ),
                      ),
            ),
            const SizedBox(height: 10),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              style: AppText.head(18),
            ),
            const SizedBox(height: 4),
            Text(
              badge.howTo,
              textAlign: TextAlign.center,
              style: AppText.body(16, color: AppColors.inkSub),
            ),
            if (!won) ...[
              const Spacer(),
              const SizedBox(height: 10),
              AppProgressBar(
                fraction: done / badge.goal,
                color: AppColors.sun,
                height: 14,
              ),
              const SizedBox(height: 4),
              Text(
                '$done of ${badge.goal}',
                style: AppText.body(16, w: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
