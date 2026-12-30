import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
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
    sayAloud: (q) => [q.sentence],
    question: (_, q, round) => _TrueFalseQuestion(q, round),
  );
}

/// First the story, then, with the story put away, the question about it.
class _TrueFalseQuestion extends StatefulWidget {
  const _TrueFalseQuestion(this.item, this.round);
  final TrueFalseItem item;
  final Round round;

  @override
  State<_TrueFalseQuestion> createState() => _TrueFalseQuestionState();
}

class _TrueFalseQuestionState extends State<_TrueFalseQuestion> {
  /// True once the story has been read and the question is showing.
  bool _asking = false;

  void _ask() {
    Speaker.instance.stop();
    setState(() => _asking = true);
    if (Speaker.instance.autoRead.value) {
      Speaker.instance.sayAll([FloLines.isItTrue, widget.item.statement]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_asking) ...[
          QuestionCard(
            instruction: 'Read the story. Remember it!',
            say: [q.sentence],
            child: Text(q.sentence, style: AppText.passage(23)),
          ),
          const SizedBox(height: 18),
          AppButton(
            'Show me the question',
            icon: Icons.arrow_forward_rounded,
            onTap: _ask,
          ),
        ] else ...[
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
            round: widget.round,
            say: '${q.statement} ${q.isTrue ? 'True' : 'False'}.',
            tip: 'Think back to the story and look for the clue.',
            review: '“${q.statement}” is ${q.isTrue ? 'true' : 'false'}.',
          ),
        ],
      ],
    );
  }
}
