import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class VerbHeroPage extends StatelessWidget {
  const VerbHeroPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<VerbHeroItem>(
    info: Activities.verbHero,
    pool: verbHeroQuestions,
    levelOf: (q) => q.level,
    idOf: (q) => q.sentence,
    sayAloud: (q) => [FloLines.gap, sayGaps(q.sentence)],
    question: (_, q, round) {
      final full = q.sentence.replaceFirst('___', q.answer);
      final parts = q.sentence.split('___');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuestionCard(
            instruction: FloLines.gap,
            say: [FloLines.gap, sayGaps(q.sentence)],
            child: Text.rich(
              TextSpan(
                style: AppText.passage(26),
                children: [
                  TextSpan(text: parts[0]),
                  TextSpan(
                    text: round.answered ? q.answer : '_____',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      backgroundColor: round.answered ? AppColors.leaf : null,
                    ),
                  ),
                  TextSpan(text: parts[1]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Choices(
            options: q.options,
            answer: q.answer,
            round: round,
            say: full,
            review: full,
          ),
        ],
      );
    },
  );
}
