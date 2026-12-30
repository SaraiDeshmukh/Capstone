import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

import 'voice_engine.dart';

VoiceEngine createVoiceEngine() => PhoneVoice();

/// Speech in the phone and desktop apps.
class PhoneVoice implements VoiceEngine {
  FlutterTts? _tts;
  void Function(int start, int end)? _onWord;

  Future<FlutterTts> _start() async {
    if (_tts case final tts?) return tts;
    final tts = _tts = FlutterTts();
    await tts.awaitSpeakCompletion(true);
    await tts.setLanguage('en-IN');
    tts.setProgressHandler((_, start, end, __) => _onWord?.call(start, end));
    return tts;
  }

  @override
  Future<void> read(
    String text, {
    required double rate,
    required void Function(int start, int end) onWord,
  }) async {
    final tts = await _start();
    _onWord = onWord;
    await tts.setSpeechRate(rate);
    await tts.speak(text);
  }

  @override
  void stop() {
    _onWord = null;
    unawaited(_tts?.stop());
  }
}
