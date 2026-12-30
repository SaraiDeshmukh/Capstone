import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class WhatHappensNextPage extends StatelessWidget {
  const WhatHappensNextPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<WhatHappensNextQuestion>(
    info: Activities.whatNext,
    pool: whatHappensNextQuestions,
    levelOf: (q) => q.level,
    idOf: (q) => q.snippet,
    sayAloud: (q) => [q.snippet, FloLines.whatNext],
    question:
        (_, q, round) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuestionCard(
              instruction: 'Read the story. What happens next?',
              say: [q.snippet, FloLines.whatNext],
              child: Text(q.snippet, style: AppText.passage(22)),
            ),
            const SizedBox(height: 16),
            Choices(
              options: q.options,
              answer: q.correct,
              round: round,
              review: q.correct,
            ),
          ],
        ),
  );
}
