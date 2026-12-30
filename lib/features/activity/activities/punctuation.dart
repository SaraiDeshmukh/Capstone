import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class PunctuationExpressionPage extends StatelessWidget {
  const PunctuationExpressionPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<PunctuationItem>(
    info: Activities.punctuation,
    pool: punctuationItems,
    levelOf: (q) => q.level,
    idOf: (q) => q.sentenceWithBlanks,
    sayAloud: (q) => [_task(q), q.fullSentence],
    question: (_, q, round) => _PunctuationQuestion(q, round),
  );
}

String _task(PunctuationItem q) =>
    q.correctPunctuation.length == 1 ? FloLines.oneMark : FloLines.moreMarks;

const _markNames = {
  '.': 'full stop',
  ',': 'comma',
  '?': 'question mark',
  '!': 'exclamation mark',
  "'": 'apostrophe',
  '"': 'speech marks',
  ':': 'colon',
  ';': 'semicolon',
  '(': 'open bracket',
  ')': 'close bracket',
  '-': 'hyphen',
};

/// Only the marks this level uses, so a beginner chooses between two and not
/// between eleven.
List<String> marksForLevel(String level) {
  final used = {
    for (final item in punctuationItems)
      if (item.level == level)
        for (final marks in item.correctPunctuation) ...marks.split(''),
  };
  return _markNames.keys.where(used.contains).toList();
}

class _PunctuationQuestion extends StatefulWidget {
  const _PunctuationQuestion(this.item, this.round);
  final PunctuationItem item;
  final Round round;

  @override
  State<_PunctuationQuestion> createState() => _PunctuationQuestionState();
}

class _PunctuationQuestionState extends State<_PunctuationQuestion> {
  late final List<String?> _filled = List.filled(
    widget.item.correctPunctuation.length,
    null,
  );
  late final List<String> _marks = marksForLevel(widget.item.level);

  int get _next => _filled.indexOf(null);
  bool get _full => _next < 0;

  void _add(String mark) {
    final gap = _next;
    if (gap < 0 || widget.round.answered) return;
    setState(() => _filled[gap] = mark);
    if (_filled.length == 1) _check();
  }

  void _undo() {
    final last = _filled.lastIndexWhere((m) => m != null);
    if (last >= 0) setState(() => _filled[last] = null);
  }

  bool _right(int gap) => widget.item.accepts(gap, _filled[gap] ?? ' ');

  void _check() => widget.round.submit(
    ok: [for (var i = 0; i < _filled.length; i++) _right(i)].every((ok) => ok),
    answer: widget.item.fullSentence,
  );

  /// Speech marks curl towards the words they belong to.
  String _shown(int gap) {
    final mark = _filled[gap]!;
    if (mark == "'") return '’';
    if (mark != '"') return mark;
    final before = _filled.take(gap).where((m) => m == '"').length;
    return before.isEven ? '“' : '”';
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    final done = widget.round.answered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: _task(q),
          say: [_task(q), q.fullSentence],
          child: _sentence(done),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final mark in _marks)
              Tile(
                mark == '"'
                    ? '“ ”'
                    : mark == "'"
                    ? '’'
                    : mark,
                label: _markNames[mark],
                size: 34,
                onTap: done || _full ? null : () => _add(mark),
              ),
          ],
        ),
        if (_filled.length > 1 && !done) ...[
          const SizedBox(height: 20),
          CheckRow(
            onCheck: _full ? _check : null,
            onUndo: _filled.first == null ? null : _undo,
          ),
        ],
      ],
    );
  }

  Widget _sentence(bool done) {
    final style = AppText.passage(25);
    var gap = 0;
    Widget box() {
      final i = gap++;
      final color =
          done
              ? (_right(i) ? AppColors.leaf : AppColors.orange)
              : _filled[i] == null
              ? AppColors.surface
              : AppColors.sunLight;
      return Container(
        width: 36,
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: !done && i == _next ? AppColors.lilacDeep : AppColors.ink,
            width: !done && i == _next ? 4 : 2,
          ),
        ),
        child: Text(
          _filled[i] == null ? '' : _shown(i),
          style: AppText.body(28, w: FontWeight.w800, height: 1),
        ),
      );
    }

    // A gap with a space before it still belongs to the word before it, so a
    // full stop never starts a new line on its own.
    final text = widget.item.sentenceWithBlanks.replaceAllMapped(
      RegExp(r'(\S) __(?=\s|$)'),
      (m) => '${m[1]}__',
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 8,
      children: [
        for (final word in text.split(' '))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (n, piece) in word.split('__').indexed) ...[
                if (n > 0) box(),
                if (piece.isNotEmpty)
                  Flexible(child: Text(piece, style: style)),
              ],
            ],
          ),
      ],
    );
  }
}
