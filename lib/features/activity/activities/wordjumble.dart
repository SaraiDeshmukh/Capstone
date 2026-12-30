import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/word_order.dart';

class WordJumbleExpandedPage extends StatelessWidget {
  const WordJumbleExpandedPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<JumbleTask>(
    info: Activities.wordJumble,
    pool: jumbleTasks,
    levelOf: (q) => q.level,
    idOf: (q) => q.text,
    sayAloud: (_) => const [FloLines.mixedWords],
    question:
        (_, q, round) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WordOrderTask(),
            const SizedBox(height: 4),
            Text(
              'Look for the capital letter first!',
              style: AppText.body(17, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            WordOrderBoard(
              words: q.correctOrder,
              answered: round.answered,
              onCheck:
                  (sentence) =>
                      round.submit(ok: sentence == q.text, answer: q.text),
            ),
          ],
        ),
  );
}
