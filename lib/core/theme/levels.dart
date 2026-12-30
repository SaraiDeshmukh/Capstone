import 'package:flutter/material.dart';

import 'ds.dart';

/// Children see "Level 1" to "Level 6". Teachers and parents see the CEFR name
/// behind it (A1 to C2), which is what is saved.
const List<String> kLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

int levelNumber(String cefr) => kLevels.indexOf(cefr) + 1;

/// "Level 2" for A2. The space never breaks across two lines.
String levelName(String cefr) {
  final n = levelNumber(cefr);
  return n == 0 ? cefr : 'Level\u00A0$n';
}

/// "A2 (Level 2)", for grown-ups.
String levelNameForAdults(String cefr) {
  final n = levelNumber(cefr);
  return n == 0 ? cefr : '$cefr (Level\u00A0$n)';
}

/// What the level means, for grown-ups.
String levelMeaning(String cefr) => switch (cefr) {
  'A1' => 'Beginner: single words and very short sentences',
  'A2' => 'Elementary: short, simple sentences',
  'B1' => 'Intermediate: short stories and longer sentences',
  'B2' => 'Upper intermediate: detailed texts and new ideas',
  'C1' => 'Advanced: long texts and unusual words',
  'C2' => 'Mastery: almost anything in English',
  _ => '',
};

Color levelColor(String cefr) => switch (cefr) {
  'A1' => AppColors.leaf,
  'A2' => AppColors.sky,
  'B1' => AppColors.sun,
  'B2' => AppColors.orange,
  'C1' => AppColors.salmon,
  _ => AppColors.lilac,
};

bool isEasyLevel(String cefr) => cefr == 'A1' || cefr == 'A2';
