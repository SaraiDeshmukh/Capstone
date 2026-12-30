import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';

import '../../config/app_secrets.dart';
import '../whisper_service.dart';
import 'speech_engine.dart';

/// Listens with OpenAI's Whisper: records to a file, then sends it off to be
/// written down. Only for the phone and desktop apps, because browsers have no
/// files to record to, and only when an OpenAI key was given at build time.
class WhisperEngine implements SpeechEngine {
  WhisperEngine({required this.expected});

  /// The sentence being read. It helps Whisper choose between similar words.
  final String Function() expected;

  static bool get available => !kIsWeb && AppSecrets.openAiApiKey.isNotEmpty;

  /// Whisper answers over the internet, so give it more time than a browser.
  static const finishLimit = Duration(seconds: 35);

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  StreamSubscription<RecordingDisposition>? _loudness;
  bool _open = false;
  int _session = 0;
  String? _path;
  late void Function(String) _onText;
  late void Function(VoiceIssue?) _onEnd;

  @override
  void start({
    required void Function() onListening,
    required void Function() onSpeech,
    required void Function(String transcript) onText,
    required void Function(VoiceIssue? issue) onEnd,
  }) async {
    final session = ++_session;
    _onText = onText;
    _onEnd = onEnd;
    try {
      if (!_open) {
        await _recorder.openRecorder();
        await _recorder.setSubscriptionDuration(
          const Duration(milliseconds: 200),
        );
        _open = true;
      }
      final dir = await getTemporaryDirectory();
      if (session != _session) return;
      _path =
          '${dir.path}/readflow_'
          '${DateTime.now().millisecondsSinceEpoch}.aac';
      await _recorder.startRecorder(toFile: _path, codec: Codec.aacADTS);
      _loudness = _recorder.onProgress?.listen((e) {
        if ((e.decibels ?? 0) > 35 && session == _session) onSpeech();
      });
      if (session == _session) onListening();
    } catch (e) {
      debugPrint('WhisperEngine: $e');
      if (session == _session) onEnd(VoiceIssue.blocked);
    }
  }

  @override
  void stop() async {
    final session = _session;
    await _stopRecorder();
    final path = _path;
    try {
      final text =
          path == null
              ? ''
              : await WhisperService.transcribe(path, prompt: expected());
      if (session != _session) return;
      _onText(text);
      _onEnd(null);
    } on WhisperException catch (e) {
      debugPrint('WhisperEngine: $e');
      if (session == _session) _onEnd(VoiceIssue.offline);
    } finally {
      if (path != null) File(path).delete().ignore();
    }
  }

  Future<void> _stopRecorder() async {
    await _loudness?.cancel();
    _loudness = null;
    if (_recorder.isRecording) await _recorder.stopRecorder();
  }

  @override
  void cancel() {
    _session++;
    _stopRecorder();
  }
}
