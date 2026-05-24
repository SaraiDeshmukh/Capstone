import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Goal difficulty levels
// ─────────────────────────────────────────────────────────────────────────────

enum GoalDifficulty { easy, medium, hard }

class GoalTarget {
  final int activities;    // number of activity sessions to complete
  final int readingSeconds; // total seconds of active reading

  const GoalTarget({required this.activities, required this.readingSeconds});

  int get readingMinutes => readingSeconds ~/ 60;
}

// ─────────────────────────────────────────────────────────────────────────────
// Snapshot of today's goal state
// ─────────────────────────────────────────────────────────────────────────────

class DailyGoalState {
  final GoalDifficulty difficulty;
  final int activitiesCompleted;
  final int readingSeconds;
  final bool celebrated; // true once the celebration has already fired today

  const DailyGoalState({
    required this.difficulty,
    required this.activitiesCompleted,
    required this.readingSeconds,
    required this.celebrated,
  });

  GoalTarget get target => DailyGoalService.targetFor(difficulty);

  bool get activitiesDone => activitiesCompleted >= target.activities;
  bool get readingDone    => readingSeconds      >= target.readingSeconds;
  bool get isComplete     => activitiesDone && readingDone;

  double get activityFraction =>
      (activitiesCompleted / target.activities).clamp(0.0, 1.0);
  double get readingFraction =>
      (readingSeconds / target.readingSeconds).clamp(0.0, 1.0);
}

// ─────────────────────────────────────────────────────────────────────────────
// Service — all reads and writes go through static methods
// ─────────────────────────────────────────────────────────────────────────────

class DailyGoalService {
  DailyGoalService._();

  static const _targets = {
    GoalDifficulty.easy:   GoalTarget(activities: 2, readingSeconds: 300),  // 5 min
    GoalDifficulty.medium: GoalTarget(activities: 3, readingSeconds: 600),  // 10 min
    GoalDifficulty.hard:   GoalTarget(activities: 5, readingSeconds: 1200), // 20 min
  };

  static GoalTarget targetFor(GoalDifficulty d) => _targets[d]!;

  // ── SharedPreferences keys ─────────────────────────────────────────────────
  static const _kDate        = 'goalDate';
  static const _kDifficulty  = 'goalDifficulty';
  static const _kActivities  = 'goalActivityCount';
  static const _kReadSecs    = 'goalReadingSeconds';
  static const _kCelebrated  = 'goalCelebrated';

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  /// Resets daily counters if the stored date is not today.
  static Future<void> _resetIfNewDay(SharedPreferences prefs) async {
    if (prefs.getString(_kDate) != _today()) {
      await prefs.setString(_kDate, _today());
      await prefs.setInt(_kActivities, 0);
      await prefs.setInt(_kReadSecs, 0);
      await prefs.setBool(_kCelebrated, false);
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Loads the current goal state (auto-resets if a new day has started).
  static Future<DailyGoalState> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    await _resetIfNewDay(prefs);

    final diffName = prefs.getString(_kDifficulty) ?? 'medium';
    final diff = GoalDifficulty.values.firstWhere(
      (d) => d.name == diffName,
      orElse: () => GoalDifficulty.medium,
    );

    return DailyGoalState(
      difficulty:            diff,
      activitiesCompleted:   prefs.getInt(_kActivities)  ?? 0,
      readingSeconds:        prefs.getInt(_kReadSecs)    ?? 0,
      celebrated:            prefs.getBool(_kCelebrated) ?? false,
    );
  }

  /// Persists the chosen difficulty level.
  static Future<void> setDifficulty(GoalDifficulty d) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDifficulty, d.name);
  }

  /// Call once each time a user completes an activity session.
  static Future<void> incrementActivity() async {
    final prefs = await SharedPreferences.getInstance();
    await _resetIfNewDay(prefs);
    await prefs.setInt(
      _kActivities,
      (prefs.getInt(_kActivities) ?? 0) + 1,
    );
  }

  /// Accumulates reading seconds. Capped at 5 minutes per call to avoid
  /// inflated values from paused sessions.
  static Future<void> addReadingSeconds(int seconds) async {
    if (seconds <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await _resetIfNewDay(prefs);
    await prefs.setInt(
      _kReadSecs,
      (prefs.getInt(_kReadSecs) ?? 0) + seconds.clamp(0, 300),
    );
  }

  /// Marks today's celebration as shown so it only fires once per day.
  static Future<void> markCelebrated() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCelebrated, true);
  }
}
