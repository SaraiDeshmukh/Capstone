import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

class MatchTheWordPage extends StatelessWidget {
  const MatchTheWordPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<MatchWordItem>(
    info: Activities.matchWord,
    pool: matchWordItems,
    levelOf: (q) => q.level,
    idOf: (q) => q.word,
    question: (_, q, round) => _MatchQuestion(q, round),
  );
}

class _MatchQuestion extends StatefulWidget {
  const _MatchQuestion(this.item, this.round);
  final MatchWordItem item;
  final Round round;

  @override
  State<_MatchQuestion> createState() => _MatchQuestionState();
}

class _MatchQuestionState extends State<_MatchQuestion> {
  @override
  void initState() {
    super.initState();
    // This game is about listening, so the word is always said once.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Speaker.instance.say(widget.item.word),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    final easy = isEasyLevel(q.level);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction:
              easy
                  ? 'Listen. Then find the word.'
                  : 'Listen. Which one is spelled right?',
          speaker: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (easy && Picture.exists(q.word)) ...[
                Picture(q.word, size: 116),
                const SizedBox(width: 28),
              ],
              SpeakButton(q.word, size: 92, label: 'Hear the word again'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Choices(
          options: q.options,
          answer: q.answer,
          round: widget.round,
          fontSize: 22,
        ),
      ],
    );
  }
}
