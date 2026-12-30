import '../../core/theme/levels.dart';

/// The four kinds of task, with the points for each one.
enum AssessmentPart {
  read(
    5,
    'act_read',
    'Read out loud',
    'Read each sentence out loud. Flo loves listening to you!',
  ),
  story(
    5,
    'act_story',
    'Tiny stories',
    'Read a tiny story and answer one question.',
  ),
  spell(
    2,
    'act_fill',
    'Missing letters',
    'Some letters fell out. Pop them back in!',
  ),
  order(
    4,
    'act_jumble',
    'Mixed-up words',
    'Tap the words to build a sentence.',
  );

  const AssessmentPart(this.points, this.picture, this.title, this.intro);
  final int points;
  final String picture;
  final String title;
  final String intro;
}

/// Adds up the score. Kept apart from the screen so it can be tested.
///
/// Every part has one task for each level, from easy to hard. After two misses
/// in a row the part ends, so a beginner never has to sit through the hardest
/// tasks; the ones that were left out count as missed.
class AssessmentScore {
  AssessmentScore({
    this.part = 0,
    this.index = 0,
    this.misses = 0,
    this.got = 0,
    this.possible = 0,
  });
  int part;
  int index;
  int misses;
  double got;
  double possible;

  static const tasks = 6;

  bool get finished => part >= AssessmentPart.values.length;
  AssessmentPart get current => AssessmentPart.values[part];

  /// How far along, from 0 to 1.
  double get progress =>
      finished
          ? 1
          : (part * tasks + index) / (AssessmentPart.values.length * tasks);

  /// Counts one answer: 1 for right, 0 for wrong, or anything in between.
  void add(double share) {
    final points = current.points;
    got += share * points;
    possible += points;
    misses = share < 0.5 ? misses + 1 : 0;
    if (index == tasks - 1 || misses >= 2) {
      possible += points * (tasks - 1 - index);
      _nextPart();
    } else {
      index++;
    }
  }

  /// Leaves a part out without marking it down, for example when there is no
  /// microphone.
  void skipPart() => _nextPart();

  void _nextPart() {
    part++;
    index = 0;
    misses = 0;
  }

  /// The level that fits. Each level is worth one sixth of the points.
  String get level {
    if (possible == 0) return 'A1';
    final share = got / possible;
    final step = (share * kLevels.length - 1e-9).ceil().clamp(
      1,
      kLevels.length,
    );
    return kLevels[step - 1];
  }

  Map<String, dynamic> toJson() => {
    'part': part,
    'index': index,
    'misses': misses,
    'got': got,
    'possible': possible,
  };

  factory AssessmentScore.fromJson(Map<String, dynamic> j) => AssessmentScore(
    part: j['part'],
    index: j['index'],
    misses: j['misses'],
    got: (j['got'] as num).toDouble(),
    possible: (j['possible'] as num).toDouble(),
  );
}
