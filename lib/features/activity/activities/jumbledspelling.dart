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

class JumbledSpellingPage extends StatelessWidget {
  const JumbledSpellingPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<SpellingTask>(
    info: Activities.jumbledSpelling,
    pool: spellingTasks,
    levelOf: (q) => q.level,
    idOf: (q) => q.answer,
    sayAloud: (q) => [FloLines.mixedLetters, q.fullSentence],
    question: (_, q, round) => _JumbleQuestion(q, round),
  );
}

class _JumbleQuestion extends StatefulWidget {
  const _JumbleQuestion(this.task, this.round);
  final SpellingTask task;
  final Round round;

  @override
  State<_JumbleQuestion> createState() => _JumbleQuestionState();
}

class _JumbleQuestionState extends State<_JumbleQuestion> {
  String get _word => widget.task.answer;

  /// Long words come with the first letter in place, and very long ones with
  /// the last letter too.
  late final Set<int> _fixed = {
    if (_word.length >= 7) 0,
    if (_word.length >= 10) _word.length - 1,
  };
  late final List<String> _tray = mixUp([
    for (var i = 0; i < _word.length; i++)
      if (!_fixed.contains(i)) _word[i],
  ], Random());

  @override
  Widget build(BuildContext context) {
    final q = widget.task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: FloLines.mixedLetters,
          say: [FloLines.mixedLetters, q.fullSentence],
          child: Row(
            children: [
              if (isEasyLevel(q.level) && Picture.exists(q.answer)) ...[
                Picture(q.answer, size: 92),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(q.sentenceWithoutWord, style: AppText.passage(25)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpellingBoard(
          answer: _word,
          fixed: _fixed,
          tray: _tray,
          round: widget.round,
          say: q.fullSentence,
        ),
      ],
    );
  }
}
