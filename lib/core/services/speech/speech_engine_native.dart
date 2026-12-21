import 'package:speech_to_text/speech_to_text.dart';

import 'speech_engine.dart';

SpeechEngine createSpeechEngine() => NativeSpeechEngine();

/// Android / iOS / desktop speech recognition through the speech_to_text
/// plugin.
class NativeSpeechEngine implements SpeechEngine {
  final SpeechToText _speech = SpeechToText();
  int _session = 0;

  @override
  void start({
    required void Function() onListening,
    required void Function() onSpeech,
    required void Function(String transcript) onText,
    required void Function(VoiceIssue? issue) onEnd,
  }) async {
    final session = ++_session;
    void end(VoiceIssue? issue) {
      if (session != _session) return;
      _session++;
      onEnd(issue);
    }

    try {
      final ready = await _speech.initialize();
      if (session != _session) return;
      if (!ready) return end(VoiceIssue.blocked);

      // initialize() ignores listeners after its first call in the app, so
      // they have to be set directly every time.
      _speech.statusListener = (status) {
        if (session != _session) return;
        if (status == SpeechToText.listeningStatus) onListening();
        if (status == SpeechToText.doneStatus) end(null);
      };
      _speech.errorListener = (error) {
        if (error.permanent) end(_issueFor(error.errorMsg));
      };
      await _speech.listen(
        onResult: (result) {
          if (session != _session) return;
          onSpeech();
          onText(result.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: false,
        ),
        // ignore: deprecated_member_use
        localeId: 'en_IN',
      );
    } catch (_) {
      end(VoiceIssue.failed);
    }
  }

  static VoiceIssue? _issueFor(String error) {
    if (error.contains('permission')) return VoiceIssue.blocked;
    if (error.contains('network')) return VoiceIssue.offline;
    if (error.contains('no_match') || error.contains('speech_timeout')) {
      return null;
    }
    return VoiceIssue.failed;
  }

  @override
  void stop() => _speech.stop();

  @override
  void cancel() {
    _session++;
    _speech.cancel();
  }
}
