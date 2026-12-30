import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'user_session.dart';

// The order matters: saved results refer to these by their position.
enum SkillCategory {
  ReadingFluency('Reading Fluency', 'Reading aloud'),
  Spelling('Spelling', 'Spelling'),
  Grammar('Grammar', 'Building sentences'),
  Comprehension('Comprehension', 'Understanding'),
  Vocabulary('Vocabulary', 'New words');

  const SkillCategory(this.savedName, this.childName);

  /// The name in the database and on grown-up pages.
  final String savedName;

  /// The name children see.
  final String childName;
}

/// One finished round of a game.
class ActivityResult {
  final String activityName;
  final SkillCategory category;
  final int pointsScored;
  final int totalPoints;

  /// Right answers and questions. Missing in results saved before 2027.
  final int? correct;
  final int? questions;

  const ActivityResult({
    required this.activityName,
    required this.category,
    required this.pointsScored,
    required this.totalPoints,
    this.correct,
    this.questions,
  });

  double get accuracy {
    final q = questions ?? 0;
    if (q > 0) return (correct ?? 0) / q * 100;
    return totalPoints == 0 ? 0 : pointsScored / totalPoints * 100;
  }

  /// One-question rounds, such as Word of the Day, earn XP but say too little
  /// about a skill to move a child up a level.
  bool get countsForLevel => questions == null || questions! >= 5;

  Map<String, dynamic> toJson() => {
    'activityName': activityName,
    'category': category.index,
    'pointsScored': pointsScored,
    'totalPoints': totalPoints,
    if (correct != null) 'correct': correct,
    if (questions != null) 'questions': questions,
  };

  static ActivityResult fromJson(Map<String, dynamic> json) => ActivityResult(
    activityName: json['activityName'],
    category: SkillCategory.values[json['category']],
    pointsScored: json['pointsScored'],
    totalPoints: json['totalPoints'],
    correct: json['correct'],
    questions: json['questions'],
  );
}

/// The rounds a learner has played at their current level. Moving to another
/// level starts a new list; totals for ever are in LearnerStats.
class UserProgressManager with ChangeNotifier {
  static final UserProgressManager _instance = UserProgressManager._internal();
  factory UserProgressManager() => _instance;
  UserProgressManager._internal();

  /// The share of right answers a skill needs.
  static const passMark = 80;

  /// A skill is judged on its latest rounds, so a shaky start doesn't hold a
  /// child back for weeks.
  static const recentRounds = 5;

  final List<ActivityResult> _results = [];
  List<ActivityResult> get results => List.unmodifiable(_results);

  static const _sharedKey = 'activityResults';

  /// Results are kept per learner, so two children sharing a device don't see
  /// each other's.
  static String get _resultsKey {
    final uid = UserSession.uid;
    return uid == null ? _sharedKey : '${_sharedKey}_$uid';
  }

  /// The level the saved results belong to.
  static String get _levelKey => '${_resultsKey}_level';

  Future<void> _write() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_levelKey, UserSession.cefrLevel);
    await prefs.setStringList(
      _resultsKey,
      _results.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  Future<void> addResult(ActivityResult result) async {
    _results.add(result);
    notifyListeners();
    await _write();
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
    final level = prefs.getString(_levelKey);
    final encoded =
        level == null || level == UserSession.cefrLevel
            ? prefs.getStringList(key) ?? []
            // The learner moved to another level on another device.
            : <String>[];
    _results
      ..clear()
      ..addAll(encoded.map((e) => ActivityResult.fromJson(jsonDecode(e))));
    notifyListeners();
  }

  /// Brings in rounds that were played on another device, for example at
  /// school. The account has every round, so the longer list is the full one.
  Future<void> syncWithAccount() async {
    final uid = UserSession.uid;
    if (uid == null) return;
    final level = UserSession.cefrLevel;
    final before = _results.length;
    try {
      final docs =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('progress')
              .orderBy('timestamp', descending: true)
              .limit(100)
              .get();
      final online = [
        for (final doc in docs.docs.reversed)
          if (doc['level'] == level)
            ActivityResult(
              activityName: doc['activity'],
              category: SkillCategory.values.firstWhere(
                (c) => c.savedName == doc['category'],
                orElse: () => SkillCategory.Vocabulary,
              ),
              pointsScored: 0,
              totalPoints: 0,
              correct: (doc['correct'] as num).toInt(),
              questions: (doc['total'] as num).toInt(),
            ),
      ];
      // Someone else may have signed in meanwhile, or the level changed.
      if (UserSession.uid != uid || UserSession.cefrLevel != level) return;
      if (online.length <= before) return;
      final playedMeanwhile = _results.skip(before).toList();
      _results
        ..clear()
        ..addAll(online)
        ..addAll(playedMeanwhile);
      notifyListeners();
      await _write();
    } catch (e) {
      debugPrint('UserProgressManager: could not load rounds. $e');
    }
  }

  List<ActivityResult> getResultsByCategory(SkillCategory category) =>
      _results.where((r) => r.category == category).toList();

  List<ActivityResult> _recent(SkillCategory category) {
    final all =
        _results
            .where((r) => r.category == category && r.countsForLevel)
            .toList();
    return all.length <= recentRounds
        ? all
        : all.sublist(all.length - recentRounds);
  }

  /// The average score of the latest rounds in a skill, from 0 to 100.
  double getCategoryAccuracy(SkillCategory category) {
    final recent = _recent(category);
    if (recent.isEmpty) return 0;
    return recent.fold<double>(0, (sum, r) => sum + r.accuracy) / recent.length;
  }

  int getCategoryAttempts(SkillCategory category) =>
      getResultsByCategory(category).length;

  int getCompletionCount(String activityName) =>
      _results.where((r) => r.activityName == activityName).length;

  bool isCategoryLeveledUp(SkillCategory category) =>
      _recent(category).isNotEmpty &&
      getCategoryAccuracy(category).round() >= passMark;

  /// True when every one of the five skills has reached the pass mark.
  bool canLevelUpCEFR() => SkillCategory.values.every(isCategoryLeveledUp);

  /// Starts a new list. Called when the level changes, so that results from
  /// one level don't count towards the next.
  Future<void> resetResults() async {
    _results.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsKey);
    await prefs.remove(_levelKey);
  }
}
