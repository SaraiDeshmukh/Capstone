import 'progresslogger.dart';
import 'progressmanager.dart';
import 'user_session.dart';

/// Saves a finished activity level and raises the learner's CEFR level when
/// every skill qualifies.
///
/// Call this *after* updating the screen and don't wait for it: the online
/// part can take seconds on a slow connection, and never finishes offline.
Future<void> recordLevelComplete({
  required String activity,
  required SkillCategory category,
  required int correct,
  required int total,
  required String level,
  required int maxXp,
  int wpm = 0,
}) async {
  // On the device first, so XP counts even without a connection.
  await UserProgressManager().addResult(ActivityResult(
    activityName: activity,
    category: category,
    pointsScored: total > 0 ? (correct * maxXp ~/ total) : 0,
    totalPoints: maxXp,
  ));
  final leveledUp = UserProgressManager().canLevelUpCEFR();
  if (leveledUp) {
    await UserSession.setCefrLevel(UserSession.getNextCefrLevel());
  }
  await logActivityProgress(
    activity: activity,
    category: switch (category) {
      SkillCategory.ReadingFluency => 'Reading Fluency',
      SkillCategory.Spelling       => 'Spelling',
      SkillCategory.Grammar        => 'Grammar',
      SkillCategory.Comprehension  => 'Comprehension',
      SkillCategory.Vocabulary     => 'Vocabulary',
    },
    wpm: wpm,
    correct: correct,
    total: total,
    level: level,
  );
}
