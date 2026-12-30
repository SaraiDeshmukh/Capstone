import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/daily_goal_service.dart';
import 'badges.dart';
import 'progressmanager.dart';
import 'user_session.dart';

/// Everything a learner has done since they started: total XP, rounds, days in
/// a row and badges. It never goes back to zero when the level changes.
///
/// Saved on the device and in the learner's account, so it follows them to
/// another device.
class LearnerStats with ChangeNotifier {
  LearnerStats._();
  static final LearnerStats instance = LearnerStats._();

  int xp = 0;
  int rounds = 0;
  int perfectRounds = 0;
  int dailyWords = 0;
  int seconds = 0;

  /// Days in a row, counting today.
  int streak = 0;
  int bestStreak = 0;
  String? _streakDate;

  /// False on the day a learner comes back after missing one.
  bool streakAlive = true;

  /// Rounds finished in each game, by its saved name.
  Map<String, int> games = {};

  /// Rounds passed in each skill, by its saved name.
  Map<String, int> passed = {};

  /// The day each badge was earned.
  Map<String, String> badges = {};

  /// The last day the Word of the Day was finished.
  String? lastWordDay;

  bool get wordDoneToday => lastWordDay == DailyGoalService.today();

  static String get _key => 'learnerStats_${UserSession.uid ?? 'guest'}';

  Map<String, dynamic> _toJson() => {
    'xp': xp,
    'rounds': rounds,
    'perfectRounds': perfectRounds,
    'dailyWords': dailyWords,
    'seconds': seconds,
    'streak': streak,
    'bestStreak': bestStreak,
    'streakDate': _streakDate,
    'games': games,
    'passed': passed,
    'badges': badges,
    'lastWordDay': lastWordDay,
  };

  /// Loads the learner who just signed in. [cloud] is the copy in their
  /// account. The two copies are merged, keeping the higher number of each.
  /// [online] says whether the account could be reached.
  Future<void> load({Map<String, dynamic>? cloud, bool online = false}) async {
    final prefs = await SharedPreferences.getInstance();
    _clear();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _merge(Map<String, dynamic>.from(jsonDecode(saved) as Map));
    }
    if (cloud != null) _merge(cloud);
    if (saved == null && cloud == null) await _startFromOlderVersion(prefs);
    // Something was played without internet: bring the account up to date.
    final behind =
        rounds > ((cloud?['rounds'] as num?) ?? 0) ||
        xp > ((cloud?['xp'] as num?) ?? 0) ||
        badges.length > ((cloud?['badges'] as Map?) ?? {}).length;
    if (online && behind) return _save();
    notifyListeners();
  }

  void _clear() {
    xp = rounds = perfectRounds = dailyWords = seconds = 0;
    streak = bestStreak = 0;
    _streakDate = lastWordDay = null;
    streakAlive = true;
    games = {};
    passed = {};
    badges = {};
  }

  void _merge(Map<String, dynamic> other) {
    int number(String key) => (other[key] as num?)?.toInt() ?? 0;
    Map<String, int> counts(String key, Map<String, int> mine) {
      final theirs = (other[key] as Map?) ?? {};
      return {
        ...mine,
        for (final e in theirs.entries)
          '${e.key}': max(mine['${e.key}'] ?? 0, (e.value as num).toInt()),
      };
    }

    xp = max(xp, number('xp'));
    rounds = max(rounds, number('rounds'));
    perfectRounds = max(perfectRounds, number('perfectRounds'));
    dailyWords = max(dailyWords, number('dailyWords'));
    seconds = max(seconds, number('seconds'));
    bestStreak = max(bestStreak, number('bestStreak'));
    games = counts('games', games);
    passed = counts('passed', passed);
    badges = {
      for (final e in ((other['badges'] as Map?) ?? {}).entries)
        '${e.key}': '${e.value}',
      ...badges,
    };
    final day = other['streakDate'] as String?;
    if (day != null &&
        (_streakDate == null || day.compareTo(_streakDate!) >= 0)) {
      streak =
          day == _streakDate ? max(streak, number('streak')) : number('streak');
      _streakDate = day;
    }
    final word = other['lastWordDay'] as String?;
    if (word != null &&
        (lastWordDay == null || word.compareTo(lastWordDay!) > 0)) {
      lastWordDay = word;
    }
  }

  /// Before 2027 the streak was kept per device, and XP only for the current
  /// level. The first learner to sign in keeps both.
  Future<void> _startFromOlderVersion(SharedPreferences prefs) async {
    final results = UserProgressManager().results;
    xp = results.fold(0, (sum, r) => sum + r.pointsScored);
    rounds = results.length;
    for (final r in results) {
      games[r.activityName] = (games[r.activityName] ?? 0) + 1;
    }
    _streakDate = prefs.getString('readingStreakDate');
    streak = prefs.getInt('readingStreak') ?? 0;
    bestStreak = streak;
    await prefs.remove('readingStreakDate');
    await prefs.remove('readingStreak');
  }

  Future<void> _save() async {
    notifyListeners();
    final json = _toJson();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(json));
    final uid = UserSession.uid;
    if (uid == null) return;
    // In the background: this can take a while, or never finish offline.
    unawaited(
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'stats': json})
          .catchError((Object e) {
            debugPrint('LearnerStats: could not save online. $e');
          }),
    );
  }

  /// Counts today. Call when the learner opens the app.
  Future<List<BadgeInfo>> touchToday() async {
    final today = DailyGoalService.today();
    if (_streakDate == today) return const [];
    final now = DateTime.now();
    final yesterday = DailyGoalService.today(
      DateTime(now.year, now.month, now.day - 1),
    );
    streakAlive = _streakDate == null || _streakDate == yesterday;
    streak = _streakDate == yesterday ? streak + 1 : 1;
    bestStreak = max(bestStreak, streak);
    _streakDate = today;
    final earned = _checkBadges();
    await _save();
    return earned;
  }

  /// Counts a finished round. Returns any badges it earned.
  Future<List<BadgeInfo>> addRound({
    required ActivityResult result,
    required int seconds,
    required bool pass,
  }) async {
    xp += result.pointsScored;
    this.seconds += seconds;
    rounds++;
    games[result.activityName] = (games[result.activityName] ?? 0) + 1;
    if (pass) {
      final skill = result.category.savedName;
      passed[skill] = (passed[skill] ?? 0) + 1;
    }
    if (result.countsForLevel && result.correct == result.questions) {
      perfectRounds++;
    }
    final earned = _checkBadges();
    await _save();
    return earned;
  }

  /// Marks today's word as done before its round is added.
  void finishTodaysWord() {
    dailyWords++;
    lastWordDay = DailyGoalService.today();
  }

  /// Call after the level changes: some badges are for reaching a level.
  Future<List<BadgeInfo>> levelChanged() async {
    final earned = _checkBadges();
    if (earned.isNotEmpty) await _save();
    return earned;
  }

  List<BadgeInfo> _checkBadges() {
    final today = DailyGoalService.today();
    final earned = [
      for (final b in kBadges)
        if (!badges.containsKey(b.id) && b.progress(this) >= b.goal) b,
    ];
    for (final b in earned) {
      badges[b.id] = today;
    }
    return earned;
  }
}
