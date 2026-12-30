import 'package:shared_preferences/shared_preferences.dart';

import '../local/user_session.dart';

enum GoalDifficulty {
  easy('Easy', games: 2, minutes: 5),
  medium('Medium', games: 3, minutes: 10),
  hard('Hard', games: 5, minutes: 20);

  const GoalDifficulty(
    this.label, {
    required this.games,
    required this.minutes,
  });
  final String label;
  final int games;
  final int minutes;
}

/// How far a learner is today.
class DailyGoalState {
  final GoalDifficulty difficulty;
  final int activitiesCompleted;
  final int readingSeconds;

  /// True once today's celebration has been shown.
  final bool celebrated;

  const DailyGoalState({
    required this.difficulty,
    required this.activitiesCompleted,
    required this.readingSeconds,
    required this.celebrated,
  });

  int get minutesRead => readingSeconds ~/ 60;
  bool get activitiesDone => activitiesCompleted >= difficulty.games;
  bool get readingDone => minutesRead >= difficulty.minutes;
  bool get isComplete => activitiesDone && readingDone;

  double get activityFraction =>
      (activitiesCompleted / difficulty.games).clamp(0.0, 1.0);
  double get readingFraction =>
      (readingSeconds / (difficulty.minutes * 60)).clamp(0.0, 1.0);
}

/// Today's goal: a number of finished games and minutes of reading. Kept per
/// learner, so children who share a device each have their own.
class DailyGoalService {
  DailyGoalService._();

  static String _key(String name) {
    final uid = UserSession.uid;
    return uid == null ? name : '${name}_$uid';
  }

  static String get _date => _key('goalDate');
  static String get _difficulty => _key('goalDifficulty');
  static String get _games => _key('goalActivityCount');
  static String get _seconds => _key('goalReadingSeconds');
  static String get _celebrated => _key('goalCelebrated');

  static String today([DateTime? now]) {
    final n = now ?? DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  static Future<SharedPreferences> _open() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_date) != today()) {
      await prefs.setString(_date, today());
      await prefs.setInt(_games, 0);
      await prefs.setInt(_seconds, 0);
      await prefs.setBool(_celebrated, false);
    }
    return prefs;
  }

  static Future<DailyGoalState> loadState() async {
    final prefs = await _open();
    final saved =
        prefs.getString(_difficulty) ?? prefs.getString('goalDifficulty');
    return DailyGoalState(
      difficulty: GoalDifficulty.values.firstWhere(
        (d) => d.name == saved,
        orElse: () => GoalDifficulty.medium,
      ),
      activitiesCompleted: prefs.getInt(_games) ?? 0,
      readingSeconds: prefs.getInt(_seconds) ?? 0,
      celebrated: prefs.getBool(_celebrated) ?? false,
    );
  }

  static Future<void> setDifficulty(GoalDifficulty d) async =>
      (await _open()).setString(_difficulty, d.name);

  /// Call once for every finished round.
  static Future<void> incrementActivity() async {
    final prefs = await _open();
    await prefs.setInt(_games, (prefs.getInt(_games) ?? 0) + 1);
  }

  /// Adds time spent in a game. At most 30 minutes at once, in case a tab was
  /// left open.
  static Future<void> addReadingSeconds(int seconds) async {
    if (seconds <= 0) return;
    final prefs = await _open();
    await prefs.setInt(
      _seconds,
      (prefs.getInt(_seconds) ?? 0) + seconds.clamp(0, 1800),
    );
  }

  static Future<void> markCelebrated() async =>
      (await _open()).setBool(_celebrated, true);
}
