import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/daily_goal_service.dart';
import 'user_session.dart';


enum SkillCategory {
  ReadingFluency,
  Spelling,
  Grammar,
  Comprehension,
  Vocabulary,
}

class ActivityResult {
  final String activityName;
  final SkillCategory category;
  final int pointsScored;
  final int totalPoints;

  ActivityResult({
    required this.activityName,
    required this.category,
    required this.pointsScored,
    required this.totalPoints,
  });

  double get accuracy => totalPoints == 0 ? 0 : (pointsScored / totalPoints) * 100;

  // 👇 Add this method to convert the object into a map
  Map<String, dynamic> toJson() => {
    'activityName': activityName,
    'category': category.index, // store enum as index
    'pointsScored': pointsScored,
    'totalPoints': totalPoints,
  };

  // 👇 Add this method to recreate the object from a map
  static ActivityResult fromJson(Map<String, dynamic> json) {
    return ActivityResult(
      activityName: json['activityName'],
      category: SkillCategory.values[json['category']], // convert index back to enum
      pointsScored: json['pointsScored'],
      totalPoints: json['totalPoints'],
    );
  }
}


class UserProgressManager with ChangeNotifier {
  static final UserProgressManager _instance = UserProgressManager._internal();
  factory UserProgressManager() => _instance;
  UserProgressManager._internal();

  final List<ActivityResult> _results = [];

  /// All activity results (read-only view).
  List<ActivityResult> get results => List.unmodifiable(_results);

Future<void> addResult(ActivityResult result) async {
  _results.add(result);
  await _saveResultsToPrefs();
  // Count every completed activity session toward today's daily goal.
  await DailyGoalService.incrementActivity();
  notifyListeners();
}
  static const _sharedKey = 'activityResults';

  /// Results are kept per learner, so two children sharing a device don't see
  /// each other's XP.
  static String get _resultsKey {
    final uid = UserSession.uid;
    return uid == null ? _sharedKey : '${_sharedKey}_$uid';
  }

Future<void> _saveResultsToPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final encoded = _results.map((r) => jsonEncode(r.toJson())).toList();
  await prefs.setStringList(_resultsKey, encoded);
}

Future<void> loadResultsFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final key = _resultsKey;
  // Results saved before keys were per learner go to whoever signs in first.
  final older = key == _sharedKey ? null : prefs.getStringList(_sharedKey);
  if (older != null) {
    if (!prefs.containsKey(key)) await prefs.setStringList(key, older);
    await prefs.remove(_sharedKey);
  }
  final encoded = prefs.getStringList(key) ?? [];
  _results.clear();
  _results.addAll(encoded.map((e) => ActivityResult.fromJson(jsonDecode(e))));
  // Notify listeners so any Provider.watch subscribers (e.g. ProgressReportPage)
  // rebuild automatically when results are restored from disk.
  notifyListeners();
}

  List<ActivityResult> getResultsByCategory(SkillCategory category) {
    return _results.where((r) => r.category == category).toList();
  }

  double getCategoryAccuracy(SkillCategory category) {
    final results = getResultsByCategory(category);
    if (results.isEmpty) return 0;
    final totalScored = results.fold<int>(0, (sum, r) => sum + r.pointsScored);
    final totalPossible = results.fold<int>(0, (sum, r) => sum + r.totalPoints);
    return totalPossible == 0 ? 0 : (totalScored / totalPossible) * 100;
  }

  int getCategoryAttempts(SkillCategory category) {
    return getResultsByCategory(category).length;
  }

  /// Returns how many times the user has completed a named activity.
  /// Used by [RfActivityCard] to render the "✓ N×" completion badge.
  int getCompletionCount(String activityName) {
    return _results.where((r) => r.activityName == activityName).length;
  }

  /// A category is considered mastered when the learner achieves ≥ 80% overall
  /// accuracy across all their attempts in it. At least one attempt is required.
  bool isCategoryLeveledUp(SkillCategory category) {
    if (getCategoryAttempts(category) == 0) return false;
    return getCategoryAccuracy(category) >= 80;
  }

  bool canLevelUpCEFR() {
    return SkillCategory.values
        .every((category) => isCategoryLeveledUp(category));
  }

  /// Clears all in-memory results AND the SharedPreferences cache.
  /// Called when the CEFR level changes so results from the previous
  /// level don't carry over into the new level's progress tracking.
  Future<void> resetResults() async {
    _results.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
    notifyListeners();
  }
}
