// The detail on the progress report: written feedback, the score of every game
// over time, the reading speed and the levels played. Children and teachers
// see the same.

import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../activity/activity_info.dart';
import 'progress_parts.dart';

/// One sentence about each skill, from the latest round that trained it.
/// [name] is set for a teacher, who reads about a child.
Map<SkillCategory, String> skillFeedback(
  List<PlayedRound> rounds, {
  String? name,
}) {
  String say(SkillCategory skill) {
    final label = skill.savedName;
    final last = rounds.where((r) => r.skill == skill).lastOrNull;
    final you = name == null;
    if (last == null) {
      return you
          ? 'Try a $label game this week!'
          : '$name has not tried $label yet.';
    }
    final score = '${last.correct} out of ${last.total}';
    if (last.percent == 100) {
      return you
          ? '$label: wonderful! You got all ${last.total} right.'
          : '$label: all ${last.total} right last time.';
    }
    if (last.percent >= UserProgressManager.passMark) {
      return you
          ? '$label: great job, $score. Keep it up!'
          : '$label: $score last time, which is a pass.';
    }
    if (last.percent >= 50) {
      return you
          ? '$label: good try, $score. You are nearly there!'
          : '$label: $score last time. Close to a pass.';
    }
    return you
        ? '$label: $score last time. Practise a bit more and you will get there!'
        : '$label: $score last time. Needs more practice.';
  }

  return {for (final skill in SkillCategory.values) skill: say(skill)};
}

class FeedbackCard extends StatelessWidget {
  const FeedbackCard(this.rounds, {super.key, this.name});
  final List<PlayedRound> rounds;
  final String? name;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.leafLight,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in skillFeedback(rounds, name: name).entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _Dot(skillColor(e.key)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(e.value, style: AppText.body(17))),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 13,
    height: 13,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.ink, width: 1.5),
    ),
  );
}

/// The days that [rounds] were played on, oldest first.
List<DateTime> _daysOf(Iterable<PlayedRound> rounds) =>
    {
        for (final r in rounds) DateTime(r.time.year, r.time.month, r.time.day),
      }.toList()
      ..sort();

/// Where each day of [days] is along a chart, with the latest value of the day.
List<FlSpot> _spots(
  List<DateTime> days,
  Iterable<PlayedRound> rounds,
  int Function(PlayedRound) value,
) {
  final last = <int, int>{
    for (final r in rounds)
      days.indexOf(DateTime(r.time.year, r.time.month, r.time.day)): value(r),
  };
  return [
    for (final x in last.keys.toList()..sort())
      FlSpot(x.toDouble(), last[x]!.toDouble()),
  ];
}

const _lineColors = [
  AppColors.primary,
  AppColors.leafDeep,
  AppColors.sunDeep,
  AppColors.lilacDeep,
  AppColors.ink,
];

class _Chart extends StatelessWidget {
  const _Chart({
    required this.days,
    required this.lines,
    required this.top,
    required this.unit,
    this.passLine,
  });
  final List<DateTime> days;
  final List<(List<FlSpot>, Color)> lines;
  final double top;
  final String unit;
  final double? passLine;

  @override
  Widget build(BuildContext context) {
    final across = max(1, days.length - 1);
    // About four dates fit under a chart on a phone.
    final every = max(1, (days.length / 4).ceil());
    Widget label(String text) => Text(text, style: AppText.fine(13));
    return SizedBox(
      height: 190,
      child: Padding(
        padding: const EdgeInsets.only(right: 22, top: 8),
        child: LineChart(
          LineChartData(
            // One day on its own sits in the middle.
            minX: days.length == 1 ? -1 : 0,
            maxX: days.length == 1 ? 1 : across.toDouble(),
            minY: 0,
            maxY: top,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: top / 4,
            ),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                if (passLine case final at?)
                  HorizontalLine(
                    y: at,
                    color: AppColors.inkSub,
                    strokeWidth: 2,
                    dashArray: [6, 5],
                  ),
              ],
            ),
            titlesData: FlTitlesData(
              topTitles: AxisTitles(),
              rightTitles: AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  interval: top / 4,
                  getTitlesWidget: (v, _) => label('${v.round()}$unit'),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final i = v.round();
                    if ((v - i).abs() > 0.01 || i < 0 || i >= days.length) {
                      return const SizedBox.shrink();
                    }
                    if ((days.length - 1 - i) % every != 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: label(shortDate(days[i])),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: [
              for (final (spots, color) in lines)
                LineChartBarData(
                  spots: spots,
                  color: color,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chart for each skill that was played, with one line for each game.
class ScoreCharts extends StatelessWidget {
  const ScoreCharts(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final skill in SkillCategory.values)
        if (rounds.where((r) => r.skill == skill && r.total > 0).toList()
            case final played when played.isNotEmpty) ...[
          _skill(skill, played),
          const SizedBox(height: 12),
        ],
    ],
  );

  Widget _skill(SkillCategory skill, List<PlayedRound> played) {
    final days = _daysOf(played);
    final games = {for (final r in played) r.activity}.toList();
    Color colorOf(int i) => _lineColors[i % _lineColors.length];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(skill.savedName, style: AppText.head(19)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final (i, game) in games.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Dot(colorOf(i)),
                    const SizedBox(width: 6),
                    Text(Activities.titleOf(game), style: AppText.fine(14)),
                  ],
                ),
            ],
          ),
          _Chart(
            days: days,
            top: 100,
            unit: '%',
            passLine: UserProgressManager.passMark.toDouble(),
            lines: [
              for (final (i, game) in games.indexed)
                (
                  _spots(
                    days,
                    played.where((r) => r.activity == game),
                    (r) => r.percent,
                  ),
                  colorOf(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Words a minute over time, and whether it has gone up or down.
class SpeedChart extends StatelessWidget {
  const SpeedChart(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) {
    final read = rounds.where((r) => r.wpm > 0).toList();
    final days = _daysOf(read);
    final spots = _spots(days, read, (r) => r.wpm);
    final most = read.map((r) => r.wpm).reduce(max);
    final change = spots.last.y - spots.first.y;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppTag(
              change > 0
                  ? 'Faster by ${change.round()} words a minute'
                  : change < 0
                  ? 'Slower by ${-change.round()} words a minute'
                  : 'Steady at ${spots.last.y.round()} words a minute',
              icon:
                  change > 0
                      ? Icons.trending_up_rounded
                      : change < 0
                      ? Icons.trending_down_rounded
                      : Icons.trending_flat_rounded,
              color: change < 0 ? AppColors.orangeLight : AppColors.leafLight,
            ),
          ),
          _Chart(
            days: days,
            top: (most / 40).ceil() * 40.0,
            unit: '',
            lines: [(spots, AppColors.primary)],
          ),
        ],
      ),
    );
  }
}

/// Each level that has been played, with the day it was first played.
class LevelPath extends StatelessWidget {
  const LevelPath(this.rounds, {super.key, required this.level});
  final List<PlayedRound> rounds;
  final String level;

  @override
  Widget build(BuildContext context) {
    final started = <String, DateTime>{};
    for (final r in rounds) {
      if (kLevels.contains(r.level)) started.putIfAbsent(r.level, () => r.time);
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final each in kLevels)
            if (started.containsKey(each) || each == level)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    AppTag(each, color: levelColor(each)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        [
                          if (started[each] case final day?)
                            'First played ${shortDate(day)}',
                          if (each == level) 'the level now',
                        ].join(', '),
                        style: AppText.body(16),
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

/// The latest rounds, each with how many answers were right.
class RoundList extends StatelessWidget {
  const RoundList(this.rounds, {super.key});
  final List<PlayedRound> rounds;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        for (final (i, r) in rounds.reversed.take(30).indexed) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.creamSoft),
          RoundRow(r),
        ],
      ],
    ),
  );
}
