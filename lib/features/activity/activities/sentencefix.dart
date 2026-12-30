import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class FixTheSentencePage extends StatelessWidget {
  const FixTheSentencePage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<FixSentenceItem>(
    info: Activities.fixSentence,
    pool: fixSentenceQuestions,
    levelOf: (q) => q.level,
    idOf: (q) => q.sentence,
    sayAloud: (q) => [FloLines.wrongWord, q.sentence],
    question: (_, q, round) => _FixQuestion(q, round),
  );
}

/// First find the wrong word, then choose the right one. Nothing to type, so
/// capitals and full stops can't make a good answer wrong.
class _FixQuestion extends StatefulWidget {
  const _FixQuestion(this.item, this.round);
  final FixSentenceItem item;
  final Round round;

  @override
  State<_FixQuestion> createState() => _FixQuestionState();
}

class _FixQuestionState extends State<_FixQuestion> {
  final Set<int> _tried = {};

  /// True once the wrong word is known, by finding it or by being shown.
  bool _found = false;

  /// A child gets a second try before Flo points at the word.
  bool get _shown => _tried.length >= 2;

  void _tap(int i) {
    if (_found) return;
    Speaker.instance.stop();
    setState(() {
      if (i == widget.item.wrongIndex) {
        _found = true;
      } else {
        _tried.add(i);
        if (_shown) _found = true;
      }
    });
    if (Speaker.instance.autoRead.value) Speaker.instance.say(_task);
  }

  String get _task =>
      !_found
          ? _tried.isEmpty
              ? FloLines.wrongWord
              : FloLines.lookAgain
          : _shown
          ? 'It was “${widget.item.wrong}”. Which word should it be?'
          : FloLines.foundIt;

  void _choose(String option) => widget.round.submit(
    ok: option == widget.item.right && !_shown,
    answer: widget.item.fixedSentence,
    tip:
        _shown && option == widget.item.right
            ? 'You chose the right word. Next time you will find it by yourself!'
            : null,
  );

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    final words = q.words;
    final done = widget.round.answered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: _task,
          say: [if (!done) _task, done ? q.fixedSentence : q.sentence],
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (var i = 0; i < words.length; i++)
                Tile(
                  done && i == q.wrongIndex
                      ? words[i].replaceFirst(q.wrong, q.right)
                      : words[i],
                  size: 22,
                  color:
                      done && i == q.wrongIndex
                          ? AppColors.leaf
                          : _found && i == q.wrongIndex
                          ? AppColors.orange
                          : _tried.contains(i)
                          ? AppColors.creamSoft
                          : AppColors.surface,
                  onTap: _found || _tried.contains(i) ? null : () => _tap(i),
                ),
            ],
          ),
        ),
        if (_found) ...[
          const SizedBox(height: 16),
          Choices(
            options: [q.right, ...q.otherOptions],
            answer: q.right,
            round: widget.round,
            onPicked: _choose,
          ),
        ],
      ],
    );
  }
}
