import 'package:flutter/foundation.dart';

enum SkillCategory {
  Pronunciation,
  Spelling,
  Grammar,
  Comprehension,
  PunctuationExpression,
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
}

class UserProgressManager with ChangeNotifier {
  static final UserProgressManager _instance = UserProgressManager._internal();
  factory UserProgressManager() => _instance;
  UserProgressManager._internal();

  final List<ActivityResult> _results = [];

  void addResult(ActivityResult result) {
    _results.add(result);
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

  bool isCategoryLeveledUp(SkillCategory category) {
    return getCategoryAccuracy(category) >= 80 &&
           getCategoryAttempts(category) >= 10;
  }

  bool canLevelUpCEFR() {
    return SkillCategory.values.every((category) => isCategoryLeveledUp(category));
  }
}
