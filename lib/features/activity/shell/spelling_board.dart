import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import 'question_parts.dart';
import 'round.dart';

/// Letter boxes with a tray of letters under them. Tap a letter and it jumps
/// into the next empty box. No typing needed.
class SpellingBoard extends StatefulWidget {
  const SpellingBoard({
    super.key,
    required this.answer,
    required this.fixed,
    required this.tray,
    required this.round,
    required this.say,
  });
  final String answer;

  /// The places of the letters that are already there.
  final Set<int> fixed;

  /// The letters to choose from, in the order they are shown.
  final List<String> tray;
  final Round round;

  /// The whole sentence, read out with the feedback.
  final String say;

  @override
  State<SpellingBoard> createState() => _SpellingBoardState();
}

class _SpellingBoardState extends State<SpellingBoard> {
  /// Which letter of the tray is in which box, in the order they were tapped.
  final Map<int, int> _placed = {};
  Map<int, Color> _colors = const {};

  int? get _nextBox {
    for (var i = 0; i < widget.answer.length; i++) {
      if (!widget.fixed.contains(i) && !_placed.containsKey(i)) return i;
    }
    return null;
  }

  String? _letterAt(int box) =>
      widget.fixed.contains(box)
          ? widget.answer[box]
          : _placed[box] == null
          ? null
          : widget.tray[_placed[box]!];

  void _place(int letter) {
    final box = _nextBox;
    if (box == null || widget.round.answered) return;
    setState(() => _placed[box] = letter);
  }

  void _take(int box) {
    if (widget.round.answered) return;
    setState(() => _placed.remove(box));
  }

  void _check() {
    final boxes = [for (var i = 0; i < widget.answer.length; i++) _letterAt(i)];
    setState(
      () =>
          _colors = {
            for (final box in _placed.keys)
              box:
                  boxes[box] == widget.answer[box]
                      ? AppColors.leaf
                      : AppColors.orange,
          },
    );
    widget.round.submit(
      ok: boxes.join() == widget.answer,
      answer: widget.answer,
      say: '${widget.answer}. ${widget.say}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.round.answered;
    final used = _placed.values.toSet();
    return Column(
      children: [
        LetterBoxes(
          letters: [
            for (var i = 0; i < widget.answer.length; i++) _letterAt(i),
          ],
          fixed: widget.fixed,
          next: done ? null : _nextBox,
          colors: _colors,
          onTap: _take,
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            for (var i = 0; i < widget.tray.length; i++)
              used.contains(i)
                  ? UsedTile(widget.tray[i], size: 28, square: true)
                  : Tile(
                    widget.tray[i],
                    size: 28,
                    square: true,
                    onTap: done ? null : () => _place(i),
                  ),
          ],
        ),
        if (!done) ...[
          const SizedBox(height: 22),
          CheckRow(
            onCheck: _nextBox == null ? _check : null,
            onUndo: _placed.isEmpty ? null : () => _take(_placed.keys.last),
          ),
        ],
      ],
    );
  }
}

/// The missing letters plus a few that look or sound alike.
List<String> letterTray(List<String> missing, Random random) {
  const vowels = ['a', 'e', 'i', 'o', 'u'];
  const lookalikes = {
    'b': 'dp',
    'c': 'ks',
    'd': 'bt',
    'f': 'vt',
    'g': 'jk',
    'h': 'nb',
    'j': 'gy',
    'k': 'cg',
    'l': 'rt',
    'm': 'nw',
    'n': 'mr',
    'p': 'bd',
    'q': 'pg',
    'r': 'ln',
    's': 'cz',
    't': 'dl',
    'v': 'fw',
    'w': 'vm',
    'x': 'sz',
    'y': 'ij',
    'z': 'sx',
  };
  final extra = <String>{
    for (final letter in missing)
      if (vowels.contains(letter))
        ...vowels
      else
        ...(lookalikes[letter] ?? '').split(''),
  }..removeAll(missing);
  final decoys = extra.toList()..shuffle(random);
  return [...missing, ...decoys.take(missing.length <= 2 ? 3 : 2)]
    ..shuffle(random);
}

/// The letters of a word in a mixed order that never spells the answer.
List<String> mixUp(List<String> letters, Random random) {
  final mixed = [...letters];
  if (letters.toSet().length < 2) return mixed;
  do {
    mixed.shuffle(random);
  } while (mixed.join() == letters.join());
  return mixed;
}
