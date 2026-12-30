import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/services/speech/voice_recorder.dart';
import '../../../core/theme/ds.dart';
import '../../../core/utils/string_similarity.dart';
import '../../../core/widgets/voice_panel.dart';
import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';
import '../shell/speak_aloud.dart';

class StorySnippetsPage extends StatelessWidget {
  const StorySnippetsPage({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<CEFRActivity>(
    info: Activities.storySnippets,
    pool: cefrActivities,
    levelOf: (q) => q.level,
    idOf: (q) => q.passage,
    sayAloud: (q) => [q.passage],
    question:
        (_, q, round) => StoryQuestion(
          item: q,
          onAnswer:
              (ok) => round.submit(
                ok: ok,
                answer: q.expectedKeywords.first,
                say: q.passage,
                review: '${q.question} ${q.expectedKeywords.first}.',
              ),
          answered: round.answered,
        ),
  );
}

/// A story and a question to answer by speaking or typing. Also used by "Find
/// my level".
class StoryQuestion extends StatefulWidget {
  const StoryQuestion({
    super.key,
    required this.item,
    required this.onAnswer,
    required this.answered,
    this.tries = 2,
  });
  final CEFRActivity item;
  final void Function(bool ok) onAnswer;
  final bool answered;

  /// How many tries before the answer counts. Two, because the microphone can
  /// mishear a right answer.
  final int tries;

  @override
  State<StoryQuestion> createState() => _StoryQuestionState();
}

class _StoryQuestionState extends State<StoryQuestion> {
  late final VoiceRecorder _voice = VoiceRecorder(
    onChanged: _refresh,
    onFinished: _mark,
  );
  final _typed = TextEditingController();

  /// Remembered for the next question, so nobody has to switch every time.
  static bool _typing = false;

  /// Opens the keyboard at once, but only right after choosing to type.
  bool _openKeyboard = false;
  int _tried = 0;
  String _said = '';

  /// True once the story has been read and the question is showing.
  bool _asking = false;

  void _show(bool question) {
    Speaker.instance.stop();
    setState(() => _asking = question);
    if (question && Speaker.instance.autoRead.value) {
      Speaker.instance.sayAll([FloLines.answerThis, widget.item.question]);
    }
  }

  @override
  void dispose() {
    _voice.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    // No microphone, or a browser that can't listen: typing always works.
    final issue = _voice.issue;
    if (issue == VoiceIssue.unsupported || issue == VoiceIssue.noMicrophone) {
      _typing = true;
    }
    setState(() {});
  }

  void _mark(String answer) {
    if (!mounted || widget.answered || answer.trim().isEmpty) return;
    final ok = mentionsAny(answer, widget.item.expectedKeywords);
    setState(() {
      _said = answer.trim();
      _tried++;
    });
    if (ok || _tried >= widget.tries) widget.onAnswer(ok);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_asking && !widget.answered) ...[
          QuestionCard(
            instruction: 'Read the story. Remember it!',
            say: [q.passage],
            child: FollowText(q.passage, size: 24),
          ),
          const SizedBox(height: 18),
          AppButton(
            'Show me the question',
            icon: Icons.arrow_forward_rounded,
            onTap: () => _show(true),
          ),
        ] else
          QuestionCard(
            instruction: FloLines.answerThis,
            say: [FloLines.answerThis, q.question],
            color: AppColors.leafLight,
            child: Text(
              q.question,
              style: AppText.passage(23, w: FontWeight.w800),
            ),
          ),
        const SizedBox(height: 18),
        if (_asking && !widget.answered) ...[
          if (_tried > 0 && !_voice.isActive) ...[
            NoteBox(
              'I got “$_said”. Think about the story and have another go!',
              icon: Icons.replay_rounded,
              color: AppColors.orangeLight,
            ),
            Center(
              child: AppTextButton(
                'Read the story again',
                icon: Icons.menu_book_rounded,
                onTap: () => _show(false),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_typing) _typeIt() else _sayIt(),
          const SizedBox(height: 6),
          if (!_voice.isActive)
            Center(
              child: AppTextButton(
                _typing ? 'Say it instead' : 'Type it instead',
                icon: _typing ? Icons.mic_rounded : Icons.keyboard_rounded,
                onTap:
                    () => setState(() {
                      _typing = !_typing;
                      _openKeyboard = _typing;
                    }),
              ),
            ),
        ],
      ],
    );
  }

  Widget _sayIt() => VoicePanel(
    recorder: _voice,
    prompt: 'Tap the mic and say your answer.',
    color: AppColors.lilacDeep,
    onStart: () async {
      await Speaker.instance.stop();
      if (mounted) _voice.start();
    },
  );

  Widget _typeIt() => Column(
    children: [
      AppTextField(
        controller: _typed,
        label: 'Your answer',
        hint: 'One word is enough',
        autofocus: _openKeyboard,
        onChanged: (_) => setState(() {}),
        onSubmitted: _mark,
      ),
      const SizedBox(height: 12),
      AppButton(
        'Check',
        icon: Icons.check_rounded,
        onTap: _typed.text.trim().isEmpty ? null : () => _mark(_typed.text),
      ),
    ],
  );
}
