import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/user_session.dart';

/// How the current question went.
class Mark {
  const Mark({required this.ok, this.answer, this.say, this.tip});
  final bool ok;

  /// The right answer, shown when the child missed it.
  final String? answer;

  /// What the speaker button on the feedback reads out.
  final String? say;

  /// One more helpful sentence.
  final String? tip;
}

/// One round of a game: which question we are on and how it is going.
class Round extends ChangeNotifier {
  Round(this.total);
  final int total;

  int index = 0;
  int right = 0;
  int skipped = 0;

  /// Right answers in a row.
  int streak = 0;

  /// Null until the question has been answered.
  Mark? mark;

  /// What to look at again: one line for each question that was missed.
  final List<String> missed = [];

  bool get answered => mark != null;
  bool get isLast => index >= total - 1;

  /// Questions that count: all but the skipped ones.
  int get counted => total - skipped;

  /// Marks the question. Later calls for the same question are ignored, so a
  /// double tap can't count twice.
  ///
  /// [answer] is shown if the child missed it. [review] is the line for the
  /// list at the end of the round, if the answer alone would make no sense.
  void submit({
    required bool ok,
    String? answer,
    String? say,
    String? tip,
    String? review,
  }) {
    if (answered) return;
    if (ok) {
      right++;
      streak++;
    } else {
      streak = 0;
      final line = review ?? answer;
      if (line != null && !missed.contains(line)) missed.add(line);
    }
    mark = Mark(ok: ok, answer: answer, say: say, tip: tip);
    notifyListeners();
  }

  /// Leaves a question out, for example when the microphone doesn't work.
  void skip() {
    if (answered) return;
    skipped++;
  }

  void next() {
    index++;
    mark = null;
    notifyListeners();
  }
}

/// Picks the questions for a round. Questions a child hasn't seen come first,
/// so playing again brings new ones until all of them have been used.
Future<List<T>> pickQuestions<T>({
  required String game,
  required List<T> pool,
  required String Function(T) idOf,
  required int count,
  Random? random,
}) async {
  final rng = random ?? Random();
  final prefs = await SharedPreferences.getInstance();
  final key =
      'seen_${UserSession.uid ?? 'guest'}_${game}_'
      '${UserSession.cefrLevel}';
  final seen = (prefs.getStringList(key) ?? const <String>[]).toSet();
  String short(T item) => idOf(item).hashCode.toRadixString(36);

  final fresh =
      pool.where((q) => !seen.contains(short(q))).toList()..shuffle(rng);
  final old = pool.where((q) => seen.contains(short(q))).toList()..shuffle(rng);
  final picked = [...fresh, ...old].take(count).toList();

  final startOver = fresh.length <= count;
  await prefs.setStringList(key, [
    if (!startOver) ...seen,
    ...picked.map(short),
  ]);
  return picked..shuffle(rng);
}
