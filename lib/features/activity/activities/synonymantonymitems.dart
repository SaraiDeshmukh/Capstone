import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class SynAntMatchPage extends StatelessWidget {
  const SynAntMatchPage({super.key});

  static String _task(SynAntQuestion q) =>
      q.isOpposite ? FloLines.opposite : FloLines.same;

  static String _sum(SynAntQuestion q) =>
      q.isOpposite
          ? '“${q.word}” is the opposite of “${q.answer}”.'
          : '“${q.word}” means the same as “${q.answer}”.';

  @override
  Widget build(BuildContext context) => ActivityShell<SynAntQuestion>(
    info: Activities.synonyms,
    pool: synAntQuestions,
    levelOf: (q) => q.level,
    idOf: (q) => '${q.type} ${q.word}',
    sayAloud: (q) => [_task(q), q.word],
    // It changes from question to question, so it is always read out.
    taskEveryTime: true,
    question:
        (_, q, round) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuestionCard(
              instruction: _task(q),
              say: [_task(q), q.word],
              // The colour and the sign make the two kinds easy to tell apart.
              color: q.isOpposite ? AppColors.lilacLight : AppColors.sunLight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(q.word, style: AppText.head(40)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    q.isOpposite
                        ? Icons.swap_horiz_rounded
                        : Icons.drag_handle_rounded,
                    size: 44,
                    color: AppColors.ink,
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        round.answered ? q.answer : '?',
                        style: AppText.head(40),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Choices(
              options: q.options,
              answer: q.answer,
              round: round,
              say: _sum(q),
              review: _sum(q),
            ),
          ],
        ),
  );
}
