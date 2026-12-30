import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import 'question_parts.dart';
import 'spelling_board.dart';

/// What to do, with a speaker for those who can't read it yet.
class WordOrderTask extends StatelessWidget {
  const WordOrderTask({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: Text(
          FloLines.mixedWords,
          style: AppText.head(23),
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(width: 12),
      const SpeakButton(FloLines.mixedWords),
    ],
  );
}

/// Mixed-up words to tap into a sentence. Tapping a word in the sentence puts
/// it back. Also used by "Find my level".
class WordOrderBoard extends StatefulWidget {
  const WordOrderBoard({
    super.key,
    required this.words,
    required this.answered,
    required this.onCheck,
  });

  /// The words in the right order.
  final List<String> words;
  final bool answered;

  /// Called with the sentence the child has made.
  final void Function(String sentence) onCheck;

  @override
  State<WordOrderBoard> createState() => _WordOrderBoardState();
}

class _WordOrderBoardState extends State<WordOrderBoard> {
  // Words are tracked by their place in this list, not by their spelling, so a
  // sentence can use the same word twice.
  late final List<String> _mixed = mixUp(widget.words, Random());
  final List<int> _placed = [];

  @override
  Widget build(BuildContext context) {
    final done = widget.answered;
    final right =
        _placed.length == _mixed.length &&
        _placed.map((i) => _mixed[i]).join(' ') == widget.words.join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child:
              _placed.isEmpty
                  ? Center(
                    child: Text(
                      'Your sentence goes here',
                      style: AppText.body(18, color: AppColors.inkMuted),
                    ),
                  )
                  : Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final i in _placed)
                        Tile(
                          _mixed[i],
                          size: 21,
                          label: '${_mixed[i]}. Tap to take it out',
                          color:
                              !done
                                  ? AppColors.sunLight
                                  : right
                                  ? AppColors.leaf
                                  : AppColors.orangeLight,
                          onTap:
                              done
                                  ? null
                                  : () => setState(() => _placed.remove(i)),
                        ),
                    ],
                  ),
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            for (var i = 0; i < _mixed.length; i++)
              _placed.contains(i)
                  ? UsedTile(_mixed[i], size: 21)
                  : Tile(
                    _mixed[i],
                    size: 21,
                    onTap: done ? null : () => setState(() => _placed.add(i)),
                  ),
          ],
        ),
        if (!done) ...[
          const SizedBox(height: 20),
          CheckRow(
            onCheck:
                _placed.length == _mixed.length
                    ? () =>
                        widget.onCheck(_placed.map((i) => _mixed[i]).join(' '))
                    : null,
            onUndo:
                _placed.isEmpty
                    ? null
                    : () => setState(() => _placed.removeLast()),
          ),
        ],
      ],
    );
  }
}
