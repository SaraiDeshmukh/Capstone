import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'voice_engine.dart';

VoiceEngine createVoiceEngine() => BrowserVoice();

/// Reads text aloud in the browser.
///
/// The browser is used directly instead of through the flutter_tts plugin: the
/// plugin ignores a new text while the old one is still being stopped, which
/// left the second of two quick taps silent.
class BrowserVoice implements VoiceEngine {
  BrowserVoice() {
    if (_isApple) _askWithFirstTap();
  }

  Completer<bool>? _reading;
  Timer? _timer;
  DateTime _stoppedAt = DateTime(2000);

  /// Kept here because Chrome never says that a text has ended when nothing
  /// holds on to it.
  // ignore: unused_field
  web.SpeechSynthesisUtterance? _utterance;

  static void _finish(Completer<bool>? job, bool ok) {
    if (job != null && !job.isCompleted) job.complete(ok);
  }

  static bool get _isApple {
    final browser = web.window.navigator;
    return RegExp('iPhone|iPad|iPod').hasMatch(browser.userAgent) ||
        // Newer iPads say that they are a Mac.
        (browser.userAgent.contains('Macintosh') && browser.maxTouchPoints > 1);
  }

  /// iPhones and iPads only allow speech right after a tap, until something
  /// was said during a tap. So the first tap anywhere says nothing at all, and
  /// from then on Flo can start talking by herself.
  void _askWithFirstTap() {
    const events = ['touchend', 'click'];
    late final JSFunction onTap;
    onTap =
        ((JSAny? _) {
          for (final event in events) {
            web.window.removeEventListener(event, onTap, true.toJS);
          }
          if (_reading != null || !_canRead) return;
          web.window.speechSynthesis.speak(web.SpeechSynthesisUtterance(''));
        }).toJS;
    for (final event in events) {
      web.window.addEventListener(event, onTap, true.toJS);
    }
  }

  /// Browsers inside other apps, such as WhatsApp, often can't read text.
  static bool get _canRead =>
      globalContext.has('speechSynthesis') &&
      globalContext.has('SpeechSynthesisUtterance');

  @override
  Future<void> read(
    String text, {
    required double rate,
    required void Function(int start, int end) onWord,
  }) async {
    if (!_canRead) return;
    final job = _reading = Completer<bool>();
    // Some browsers drop a text that comes straight after a stop.
    if (DateTime.now().difference(_stoppedAt).inMilliseconds < 60) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (job.isCompleted) return;
    }
    final voice = _bestVoice();
    final utterance =
        _utterance =
            web.SpeechSynthesisUtterance(text)
              ..lang = voice?.lang ?? 'en-IN'
              ..rate = rate
              ..pitch = voice != null && isMansVoice(voice.name) ? 1.35 : 1.15;
    if (voice != null) utterance.voice = voice;
    utterance
      ..onboundary =
          ((web.SpeechSynthesisEvent event) {
            if (event.name == 'sentence' || job.isCompleted) return;
            final start = event.charIndex;
            var end = start;
            while (end < text.length && !' \n'.contains(text[end])) {
              end++;
            }
            onWord(start, end);
          }).toJS
      ..onstart = ((JSAny? _) => _keepGoing(job, voice)).toJS
      ..onend = ((JSAny? _) => _finish(job, true)).toJS
      ..onerror = ((JSAny? _) => _finish(job, false)).toJS;
    // A browser without voices never says that anything went wrong.
    _timer = Timer(const Duration(seconds: 5), () => _finish(job, false));
    web.window.speechSynthesis.speak(utterance);
    await job.future;
    if (identical(job, _reading)) _timer?.cancel();
  }

  /// Chrome goes quiet after 15 seconds with a voice from the internet, unless
  /// it is nudged.
  void _keepGoing(Completer<bool> job, web.SpeechSynthesisVoice? voice) {
    if (!identical(job, _reading) || job.isCompleted) return;
    _timer?.cancel();
    if (voice?.localService ?? true) return;
    _timer = Timer.periodic(const Duration(seconds: 14), (timer) {
      if (job.isCompleted) return timer.cancel();
      web.window.speechSynthesis
        ..pause()
        ..resume();
    });
  }

  web.SpeechSynthesisVoice? _bestVoice() {
    web.SpeechSynthesisVoice? best;
    var top = 0;
    for (final voice in web.window.speechSynthesis.getVoices().toDart) {
      final score = voiceScore(voice.name, voice.lang);
      if (score > top) (best, top) = (voice, score);
    }
    return best;
  }

  @override
  void stop() {
    if (_reading case final job? when !job.isCompleted) {
      _timer?.cancel();
      _finish(job, false);
      web.window.speechSynthesis.cancel();
      _stoppedAt = DateTime.now();
    }
  }
}
