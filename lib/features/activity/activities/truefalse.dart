import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class TrueFalsePage extends StatelessWidget {
  const TrueFalsePage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<TrueFalseItem>(
    info: Activities.trueFalse,
    pool: trueFalseItems,
    levelOf: (q) => q.level,
    idOf: (q) => q.sentence + q.statement,
    sayAloud: (q) => [q.sentence, FloLines.isItTrue, q.statement],
    question:
        (_, q, round) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuestionCard(
              instruction: 'Read the story.',
              say: [q.sentence],
              child: Text(q.sentence, style: AppText.passage(23)),
            ),
            const SizedBox(height: 12),
            QuestionCard(
              instruction: FloLines.isItTrue,
              say: [FloLines.isItTrue, q.statement],
              color: AppColors.leafLight,
              child: Text(
                q.statement,
                style: AppText.passage(23, w: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 16),
            Choices(
              options: const ['True', 'False'],
              shuffle: false,
              icons: const {
                'True': Icons.thumb_up_alt_rounded,
                'False': Icons.thumb_down_alt_rounded,
              },
              answer: q.isTrue ? 'True' : 'False',
              round: round,
              say: '${q.statement} ${q.isTrue ? 'True' : 'False'}.',
              tip: 'Read the story once more and look for the clue.',
              review: '“${q.statement}” is ${q.isTrue ? 'true' : 'false'}.',
            ),
          ],
        ),
  );
}
