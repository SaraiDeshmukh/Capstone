import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';
import '../shell/spelling_board.dart';

class SpellingGamePage extends StatelessWidget {
  const SpellingGamePage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<SpellingTask>(
    info: Activities.fillBlanks,
    pool: spellingTasks,
    levelOf: (q) => q.level,
    idOf: (q) => q.answer,
    sayAloud: (q) => [FloLines.missingLetters, q.fullSentence],
    question: (_, q, round) => _FillQuestion(q, round),
  );
}

class _FillQuestion extends StatefulWidget {
  const _FillQuestion(this.task, this.round);
  final SpellingTask task;
  final Round round;

  @override
  State<_FillQuestion> createState() => _FillQuestionState();
}

class _FillQuestionState extends State<_FillQuestion> {
  late final _tray = letterTray(widget.task.missingLetters, Random());

  @override
  Widget build(BuildContext context) {
    final q = widget.task;
    final word = q.gappedWord;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: FloLines.missingLetters,
          say: [FloLines.missingLetters, q.fullSentence],
          child: Row(
            children: [
              if (isEasyLevel(q.level) && Picture.exists(q.answer)) ...[
                Picture(q.answer, size: 92),
                const SizedBox(width: 14),
              ],
              Expanded(child: Text(q.prompt, style: AppText.passage(25))),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpellingBoard(
          answer: q.answer,
          fixed: {
            for (var i = 0; i < word.length; i++)
              if (word[i] != '_') i,
          },
          tray: _tray,
          round: widget.round,
          say: q.fullSentence,
        ),
      ],
    );
  }
}
