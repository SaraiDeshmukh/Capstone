import 'dart:async';

import '../services/daily_goal_service.dart';
import 'badges.dart';
import 'learner_stats.dart';
import 'progresslogger.dart';
import 'progressmanager.dart';
import 'user_session.dart';

/// What a finished round earned.
class RoundOutcome {
  const RoundOutcome({
    required this.xp,
    required this.passed,
    required this.badges,
    this.newLevel,
  });
  final int xp;
  final bool passed;
  final List<BadgeInfo> badges;

  /// The new level, if this round moved the learner up.
  final String? newLevel;
}

/// How many right answers out of [total] count as a pass (80%).
int passScore(int total) => (total * UserProgressManager.passMark / 100).ceil();

/// Saves a finished round: XP, today's goal, badges and, when every skill has
/// reached the pass mark, the next level.
///
/// Everything is saved on the device before this returns. The online copy is
/// written in the background, so a slow connection never holds a child up.
Future<RoundOutcome> saveRound({
  required String activity,
  required SkillCategory category,
  required int correct,
  required int total,
  required int maxXp,
  required int seconds,
  int wpm = 0,
}) async {
  final level = UserSession.cefrLevel;
  final result = ActivityResult(
    activityName: activity,
    category: category,
    pointsScored: total > 0 ? (correct * maxXp / total).round() : 0,
    totalPoints: maxXp,
    correct: correct,
    questions: total,
  );
  final passed = correct >= passScore(total);

  final progress = UserProgressManager();
  await progress.addResult(result);
  await DailyGoalService.incrementActivity();
  await DailyGoalService.addReadingSeconds(seconds);
  final badges = [
    ...await LearnerStats.instance.addRound(
      result: result,
      seconds: seconds,
      pass: passed,
    ),
  ];

  unawaited(
    logActivityProgress(
      activity: activity,
      category: category.savedName,
      wpm: wpm,
      correct: correct,
      total: total,
      level: level,
    ),
  );

  String? newLevel;
  final next = UserSession.getNextCefrLevel();
  if (next != level && progress.canLevelUpCEFR()) {
    await UserSession.setCefrLevel(next);
    badges.addAll(await LearnerStats.instance.levelChanged());
    newLevel = next;
  }
  return RoundOutcome(
    xp: result.pointsScored,
    passed: passed,
    badges: badges,
    newLevel: newLevel,
  );
}
