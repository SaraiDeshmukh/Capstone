import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/picture.dart';
import '../../activity/activity_info.dart';

/// A finished round, as saved in the learner's account.
class PlayedRound {
  const PlayedRound({
    required this.activity,
    required this.skill,
    required this.correct,
    required this.total,
    required this.wpm,
    required this.level,
    required this.time,
  });
  final String activity;
  final SkillCategory skill;
  final int correct;
  final int total;
  final int wpm;
  final String level;
  final DateTime time;

  int get percent => total == 0 ? 0 : (correct / total * 100).round();

  /// Null for records that can't be understood.
  static PlayedRound? from(Map<String, dynamic> data) {
    final when = data['timestamp'];
    final category = '${data['category']}'.toLowerCase().trim();
    // Reading Fluency was once called Pronunciation.
    final skill =
        category == 'pronunciation'
            ? SkillCategory.ReadingFluency
            : SkillCategory.values
                .where((s) => s.savedName.toLowerCase() == category)
                .firstOrNull;
    if (when is! Timestamp || skill == null) return null;
    return PlayedRound(
      activity: '${data['activity'] ?? ''}',
      skill: skill,
      correct: (data['correct'] as num?)?.toInt() ?? 0,
      total: (data['total'] as num?)?.toInt() ?? 0,
      wpm: (data['wpm'] as num?)?.toInt() ?? 0,
      level: '${data['level'] ?? ''}',
      time: when.toDate(),
    );
  }
}

class SkillScore {
  const SkillScore(this.percent, this.rounds);
  final int percent;
  final int rounds;
  bool get ready => rounds > 0 && percent >= UserProgressManager.passMark;
}

/// The score of each skill on [level], worked out like in the child's own app:
/// the average of the latest rounds.
Map<SkillCategory, SkillScore> skillScores(
  List<PlayedRound> rounds,
  String level,
) {
  SkillScore score(SkillCategory skill) {
    final all =
        rounds
            .where((r) => r.skill == skill && r.level == level && r.total >= 5)
            .toList();
    if (all.isEmpty) return const SkillScore(0, 0);
    final recent = all.sublist(
      max(0, all.length - UserProgressManager.recentRounds),
    );
    final sum = recent.fold<double>(
      0,
      (sum, r) => sum + r.correct / r.total * 100,
    );
    return SkillScore((sum / recent.length).round(), all.length);
  }

  return {for (final skill in SkillCategory.values) skill: score(skill)};
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "today", "yesterday" or "3 Jan".
String shortDate(DateTime time, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days =
      DateTime(
        today.year,
        today.month,
        today.day,
      ).difference(DateTime(time.year, time.month, time.day)).inDays;
  if (days == 0) return 'today';
  if (days == 1) return 'yesterday';
  final year = time.year == today.year ? '' : ' ${time.year}';
  return '${time.day} ${_months[time.month - 1]}$year';
}

/// A skill with its score, and a line at the pass mark.
class SkillBar extends StatelessWidget {
  const SkillBar({
    super.key,
    required this.label,
    required this.color,
    required this.percent,
    required this.played,
    this.note,
  });
  final String label;
  final Color color;
  final int percent;
  final bool played;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ready = played && percent >= UserProgressManager.passMark;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: AppText.body(18, w: FontWeight.w800)),
              ),
              if (note != null) ...[
                Text(note!, style: AppText.fine(15)),
                const SizedBox(width: 12),
              ],
              if (ready) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: AppColors.success,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                played ? '$percent%' : 'Not played yet',
                style: AppText.body(
                  played ? 18 : 16,
                  w: played ? FontWeight.w800 : FontWeight.w600,
                  color: played ? AppColors.ink : AppColors.inkSub,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LayoutBuilder(
            builder:
                (_, box) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppProgressBar(
                      fraction: played ? percent / 100 : 0,
                      color: color,
                      height: 20,
                    ),
                    Positioned(
                      left:
                          box.maxWidth * UserProgressManager.passMark / 100 -
                          1.5,
                      top: -3,
                      bottom: -3,
                      child: Container(width: 3, color: AppColors.ink),
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }
}

/// Rounds, right answers and days since Monday.
class WeekTiles extends StatelessWidget {
  const WeekTiles(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final week = rounds.where((r) => !r.time.isBefore(monday)).toList();
    final days = {for (final r in week) (r.time.month, r.time.day)}.length;
    final right = week.fold<int>(0, (sum, r) => sum + r.correct);
    Widget tile(String number, String label, Color color) => PopBox(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      child: Column(
        children: [
          FittedBox(child: Text(number, style: AppText.head(34))),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.body(16, w: FontWeight.w700, height: 1.2),
          ),
        ],
      ),
    );
    return EqualRow(
      gap: 10,
      children: [
        tile(
          '${week.length}',
          week.length == 1 ? 'game' : 'games',
          AppColors.leafLight,
        ),
        tile(
          '$right',
          right == 1 ? 'right answer' : 'right answers',
          AppColors.sunLight,
        ),
        tile('$days', days == 1 ? 'day' : 'days', AppColors.skyLight),
      ],
    );
  }
}

/// Bars with a number on top and something underneath.
class _Bars extends StatelessWidget {
  const _Bars({required this.bars, this.line});
  final List<({double part, String top, Widget below, Color color, String say})>
  bars;

  /// Where to draw the pass line, from 0 to 1.
  final double? line;

  static const _height = 130.0;
  static const _topSpace = 24.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final bar in bars)
            Expanded(
              child: Semantics(
                label: bar.say,
                excludeSemantics: true,
                child: Tooltip(
                  message: bar.say,
                  child: Column(
                    children: [
                      SizedBox(
                        height: _height + _topSpace,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                bar.top,
                                style: AppText.fine(
                                  15,
                                  color: AppColors.ink,
                                  w: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              constraints: const BoxConstraints(maxWidth: 44),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              height: max(6, _height * bar.part),
                              decoration: BoxDecoration(
                                color: bar.color,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                                border: Border.all(
                                  color: AppColors.ink,
                                  width: 2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      bar.below,
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      if (line case final at?)
        Positioned(
          left: 0,
          right: 0,
          top: _topSpace + _height * (1 - at),
          child: IgnorePointer(
            child: Row(
              children: [
                for (var i = 0; i < 40; i++)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i.isEven ? AppColors.inkSub : Colors.transparent,
                    ),
                  ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// The scores of the latest rounds, newest on the right.
class ScoreBars extends StatelessWidget {
  const ScoreBars(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final count = box.maxWidth < 420 ? 6 : 10;
      final last = rounds.sublist(max(0, rounds.length - count));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bars(
            line: UserProgressManager.passMark / 100,
            bars: [
              for (final r in last)
                (
                  part: r.percent / 100,
                  top: '${r.percent}%',
                  color: skillColor(r.skill),
                  say:
                      '${Activities.titleOf(r.activity)}, '
                      '${shortDate(r.time)}: ${r.correct} out of ${r.total}',
                  below: Picture(_pictureOf(r.activity), size: 32),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Bars above the dotted line passed.',
            textAlign: TextAlign.center,
            style: AppText.body(16),
          ),
        ],
      );
    },
  );

  static String _pictureOf(String savedName) => Activities.all
      .where((a) => a.savedName == savedName)
      .map((a) => a.picture)
      .firstWhere((_) => true, orElse: () => 'badge_star');
}

/// Words per minute in the latest reading-aloud rounds.
class SpeedBars extends StatelessWidget {
  const SpeedBars(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final count = box.maxWidth < 420 ? 5 : 8;
      final all = rounds.where((r) => r.wpm > 0).toList();
      final last = all.sublist(max(0, all.length - count));
      final most = last.map((r) => r.wpm).reduce(max);
      return _Bars(
        bars: [
          for (final r in last)
            (
              part: r.wpm / most,
              top: '${r.wpm}',
              color: AppColors.sky,
              say: '${shortDate(r.time)}: ${r.wpm} words a minute',
              below: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(shortDate(r.time), style: AppText.fine(13)),
              ),
            ),
        ],
      );
    },
  );
}

/// One round in the teacher's list.
class RoundRow extends StatelessWidget {
  const RoundRow(this.round, {super.key});
  final PlayedRound round;

  @override
  Widget build(BuildContext context) {
    final passed = round.percent >= UserProgressManager.passMark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: skillColor(round.skill),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Activities.titleOf(round.activity),
                  style: AppText.fine(
                    16,
                    color: AppColors.ink,
                    w: FontWeight.w800,
                  ),
                ),
                Text(
                  [
                    round.skill.savedName,
                    if (round.level.isNotEmpty) levelNameForAdults(round.level),
                    shortDate(round.time),
                  ].join(', '),
                  style: AppText.fine(14),
                ),
              ],
            ),
          ),
          Text(
            '${round.correct} of ${round.total}',
            style: AppText.fine(16, color: AppColors.ink, w: FontWeight.w800),
          ),
          const SizedBox(width: 8),
          Icon(
            passed
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            semanticLabel: passed ? 'Passed' : 'Not passed',
            color: passed ? AppColors.success : AppColors.inkMuted,
          ),
        ],
      ),
    );
  }
}
