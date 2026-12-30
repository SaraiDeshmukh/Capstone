import 'package:flutter/material.dart';

import '../../../core/services/ai_coach_service.dart';
import '../../../core/services/speaker.dart';
import '../../../core/services/speech/voice_recorder.dart';
import '../../../core/services/speech/whisper_engine.dart';
import '../../../core/theme/ds.dart';
import '../../../core/utils/string_similarity.dart';
import '../../../core/widgets/voice_panel.dart';
import 'question_parts.dart';
import 'round.dart';

/// Counts words and speaking time over a round, for words per minute.
class ReadingPace {
  int _words = 0;
  Duration _time = Duration.zero;

  void add(int words, Duration time) {
    _words += words;
    _time += time;
  }

  int get wordsPerMinute =>
      _time.inSeconds < 2 ? 0 : (_words * 60000 / _time.inMilliseconds).round();
}

/// A text to listen to and then say out loud. The child gets two tries, and
/// after the first one the words to practise are marked in the text.
class SpeakAloudQuestion extends StatefulWidget {
  const SpeakAloudQuestion({
    super.key,
    required this.text,
    required this.round,
    required this.passAt,
    required this.instruction,
    required this.prompt,
    required this.pace,
    this.praise,
    this.useWhisper = false,
    this.coach = false,
  });
  final String text;
  final Round round;

  /// The share of the words that has to be heard, from 0 to 1.
  final double passAt;
  final String instruction;
  final String prompt;
  final ReadingPace pace;

  /// Said after a good reading. Gets the seconds it took.
  final String Function(int seconds)? praise;
  final bool useWhisper;

  /// Shows "Ask AI Coach". Off for now: the service is not connected yet.
  final bool coach;

  @override
  State<SpeakAloudQuestion> createState() => _SpeakAloudQuestionState();
}

class _SpeakAloudQuestionState extends State<SpeakAloudQuestion> {
  late final bool _whisper = widget.useWhisper && WhisperEngine.available;
  late final VoiceRecorder _voice =
      _whisper
          ? VoiceRecorder(
            onChanged: _refresh,
            onFinished: _onHeard,
            engine: WhisperEngine(expected: () => widget.text),
            finishLimit: WhisperEngine.finishLimit,
          )
          : VoiceRecorder(onChanged: _refresh, onFinished: _onHeard);

  int _tries = 0;
  String _said = '';
  List<bool>? _heard;
  bool _coachBusy = false;
  String _coachTip = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Speaker.instance.sayAll([
        // Flo explains the game once.
        if (widget.round.index == 0) widget.instruction,
        widget.text,
      ]),
    );
  }

  @override
  void dispose() {
    _voice.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _startMic() async {
    // Otherwise the microphone hears the app's own voice.
    await Speaker.instance.stop();
    if (!mounted) return;
    setState(() => _coachTip = '');
    _voice.start();
  }

  void _onHeard(String transcript) {
    if (!mounted || widget.round.answered) return;
    final target = speechWords(widget.text);
    final spoken = speechWords(transcript);
    final heard = fuzzyMatches(target, spoken);
    final matched = heard.where((w) => w).length;
    final longest =
        target.length > spoken.length ? target.length : spoken.length;
    widget.pace.add(spoken.length, _voice.spokenFor);
    setState(() {
      _said = transcript;
      _heard = heard;
      _tries++;
    });
    if (longest > 0 && matched / longest >= widget.passAt) {
      widget.round.submit(
        ok: true,
        say: widget.text,
        tip: widget.praise?.call(_voice.spokenFor.inSeconds),
      );
    } else if (_tries >= 2) {
      widget.round.submit(
        ok: false,
        say: widget.text,
        tip: 'Tap the speaker and say it along with me.',
        review: widget.text,
      );
    }
  }

  Future<void> _askCoach() async {
    final target = speechWords(widget.text);
    setState(() => _coachBusy = true);
    final tip = await AiCoachService.getPronunciationFeedback(
      targetPassage: widget.text,
      spokenText: _said,
      matchedWords: (_heard ?? const []).where((w) => w).length,
      totalWords: target.length,
    );
    if (!mounted) return;
    setState(() {
      _coachBusy = false;
      _coachTip = tip;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.round.answered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: widget.instruction,
          say: [widget.text],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FollowText(widget.text, heard: _heard),
              const SizedBox(height: 16),
              const SpeedPicker(),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_tries == 1 && !done && !_voice.isActive) ...[
          const NoteBox(
            'Nearly! Say the orange words slowly and try once more.',
            icon: Icons.replay_rounded,
            color: AppColors.orangeLight,
          ),
          const SizedBox(height: 16),
        ],
        if (!done)
          VoicePanel(
            recorder: _voice,
            onStart: _startMic,
            prompt: widget.prompt,
            color: AppColors.lilacDeep,
          ),
        if (widget.coach && _said.isNotEmpty && !_voice.isActive) ...[
          const SizedBox(height: 14),
          if (_coachTip.isNotEmpty)
            NoteBox(
              _coachTip,
              title: 'AI Coach',
              icon: Icons.smart_toy_rounded,
              color: AppColors.lilacLight,
            )
          else
            AppButton.outline(
              _coachBusy ? 'Thinking…' : 'Ask AI Coach',
              icon: Icons.smart_toy_rounded,
              onTap: _coachBusy ? null : _askCoach,
            ),
        ],
      ],
    );
  }
}

/// Text that lights up word by word while it is being read out. After a try,
/// the words that were not heard are marked.
class FollowText extends StatelessWidget {
  const FollowText(this.text, {super.key, this.heard, this.size = 27});
  final String text;

  /// One entry for each of the [speechWords] of [text].
  final List<bool>? heard;
  final double size;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      Speaker.instance.saying,
      Speaker.instance.place,
    ]),
    builder: (_, __) {
      final reading = Speaker.instance.saying.value == text;
      final (start, end) = Speaker.instance.place.value;
      final style = AppText.passage(size);
      final spans = <TextSpan>[];
      var at = 0;
      var n = 0;
      for (final word in text.split(' ')) {
        final from = at;
        at += word.length + 1;
        final count = speechWords(word).length;
        final missed =
            heard != null && heard!.skip(n).take(count).any((ok) => !ok);
        n += count;
        final now = reading && end > start && start >= from && start < at - 1;
        if (from > 0) spans.add(const TextSpan(text: ' '));
        spans.add(
          TextSpan(
            text: word,
            style:
                now
                    ? const TextStyle(backgroundColor: AppColors.sun)
                    : missed
                    ? const TextStyle(
                      color: AppColors.orangeDeep,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.orangeDeep,
                    )
                    : null,
          ),
        );
      }
      return Text.rich(TextSpan(style: style, children: spans));
    },
  );
}
