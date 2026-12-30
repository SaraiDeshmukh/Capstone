import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import 'round.dart';

/// The card at the top of a question: what to do, a speaker button, and the
/// question itself.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.instruction,
    required this.child,
    this.say,
    this.color = AppColors.surface,
    this.speaker = true,
  });

  /// One short line, such as "Which word fits?".
  final String instruction;

  /// The lines that the speaker reads, one after the other. Leave it out to
  /// read only [instruction].
  final List<String>? say;
  final Widget child;
  final Color color;
  final bool speaker;

  @override
  Widget build(BuildContext context) => AppCard(
    color: color,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  instruction,
                  style: AppText.body(18, w: FontWeight.w800),
                ),
              ),
            ),
            if (speaker) ...[
              const SizedBox(width: 10),
              SpeakButton.all(say ?? [instruction]),
            ],
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

/// Answer buttons. The order is mixed once per question and then stays put.
class Choices extends StatefulWidget {
  const Choices({
    super.key,
    required this.options,
    required this.answer,
    required this.round,
    this.say,
    this.tip,
    this.review,
    this.shuffle = true,
    this.icons = const {},
    this.fontSize = 20,
    this.onPicked,
  });
  final List<String> options;
  final String answer;
  final Round round;
  final String? say;
  final String? tip;
  final String? review;
  final bool shuffle;
  final Map<String, IconData> icons;
  final double fontSize;

  /// Takes the pick instead of marking the question straight away.
  final void Function(String option)? onPicked;

  @override
  State<Choices> createState() => _ChoicesState();
}

class _ChoicesState extends State<Choices> {
  late final List<String> _options = [...widget.options];
  String? _picked;

  @override
  void initState() {
    super.initState();
    if (widget.shuffle) _options.shuffle();
  }

  void _pick(String option) {
    if (_picked != null) return;
    setState(() => _picked = option);
    final onPicked = widget.onPicked;
    if (onPicked != null) return onPicked(option);
    widget.round.submit(
      ok: option == widget.answer,
      answer: widget.answer,
      say: widget.say,
      tip: widget.tip,
      review: widget.review,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final longest = _options
          .map((o) => o.length)
          .reduce((a, b) => a > b ? a : b);
      // Two columns when every option fits on one line there.
      final half = (box.maxWidth - 12) / 2;
      final twoColumns = longest * widget.fontSize * 0.62 + 52 < half;
      return Wrap(
        spacing: 12,
        runSpacing: 10,
        children: [
          for (final option in _options)
            SizedBox(
              width: twoColumns ? half : box.maxWidth,
              child: _button(option, center: twoColumns),
            ),
        ],
      );
    },
  );

  Widget _button(String option, {required bool center}) {
    final done = _picked != null;
    final right = option == widget.answer;
    final picked = option == _picked;
    final color =
        !done
            ? AppColors.surface
            : right
            ? AppColors.leaf
            : picked
            ? AppColors.orange
            : AppColors.surface;
    final icon =
        done && right
            ? Icons.check_rounded
            : done && picked
            ? Icons.close_rounded
            : widget.icons[option];
    return Opacity(
      opacity: done && !right && !picked ? 0.55 : 1,
      child: Pressable(
        label: option,
        onTap: done ? null : () => _pick(option),
        builder:
            (_, pressed) => PopBox(
              color: color,
              radius: AppRadius.md,
              minHeight: 62,
              pressed: pressed,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisAlignment:
                    center ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 26, color: AppColors.ink),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      option,
                      textAlign: center ? TextAlign.center : TextAlign.start,
                      style: AppText.body(
                        widget.fontSize,
                        w: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }
}

/// A letter, word or mark that can be tapped into place.
class Tile extends StatelessWidget {
  const Tile(
    this.text, {
    super.key,
    required this.onTap,
    this.color = AppColors.surface,
    this.size = 24,
    this.square = false,
    this.label,
  });
  final String text;
  final VoidCallback? onTap;
  final Color color;
  final double size;
  final bool square;
  final String? label;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label ?? text,
    onTap: onTap,
    builder:
        (_, pressed) => PopBox(
          color: color,
          radius: AppRadius.sm,
          depth: onTap == null ? 0 : 4,
          pressed: pressed,
          minHeight: 52,
          width: square ? 52 : null,
          padding: EdgeInsets.symmetric(
            horizontal: square ? 2 : 14,
            vertical: 7,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              text,
              style: AppText.body(size, w: FontWeight.w800, height: 1.3),
            ),
          ),
        ),
  );
}

/// Where a tile has been used: keeps its place in the tray, so the other tiles
/// don't jump around.
class UsedTile extends StatelessWidget {
  const UsedTile(this.text, {super.key, this.size = 24, this.square = false});
  final String text;
  final double size;
  final bool square;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: 0.25,
      child: Tile(
        text,
        onTap: null,
        size: size,
        square: square,
        color: AppColors.creamSoft,
      ),
    ),
  );
}

/// A line of boxes for the letters of a word. It shrinks to fit the screen.
class LetterBoxes extends StatelessWidget {
  const LetterBoxes({
    super.key,
    required this.letters,
    required this.fixed,
    this.next,
    this.colors = const {},
    this.onTap,
  });

  /// The letter in each box. Null for an empty one.
  final List<String?> letters;

  /// Boxes the child can't change.
  final Set<int> fixed;

  /// The box the next letter goes into.
  final int? next;
  final Map<int, Color> colors;
  final void Function(int index)? onTap;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letters.length; i++)
          GestureDetector(
            onTap:
                fixed.contains(i) || letters[i] == null
                    ? null
                    : () => onTap?.call(i),
            child: Container(
              width: 48,
              height: 58,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color:
                    colors[i] ??
                    (fixed.contains(i)
                        ? AppColors.creamSoft
                        : letters[i] == null
                        ? AppColors.surface
                        : AppColors.sunLight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i == next ? AppColors.lilacDeep : AppColors.ink,
                  width: i == next ? 4 : 2,
                ),
              ),
              child: Text(
                letters[i] ?? '',
                style: AppText.body(30, w: FontWeight.w800, height: 1.1),
              ),
            ),
          ),
      ],
    ),
  );
}

/// "Check my answer", with a way to undo beside it.
class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.onCheck, required this.onUndo});

  /// Null until there is something to check.
  final VoidCallback? onCheck;

  /// Null when there is nothing to undo.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 2,
        child: AppButton.outline(
          'Undo',
          icon: Icons.undo_rounded,
          onTap: onUndo,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: 3,
        child: AppButton('Check', icon: Icons.check_rounded, onTap: onCheck),
      ),
    ],
  );
}

/// Reads "It’s a ___." as "It’s a, blank." instead of saying the underscores.
String sayGaps(String text) =>
    text.replaceAll(RegExp(r'_+'), ', blank, ').replaceAll(RegExp(r'\s+'), ' ');
