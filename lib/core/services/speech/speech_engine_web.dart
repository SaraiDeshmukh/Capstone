import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'speech_engine.dart';

SpeechEngine createSpeechEngine() => WebSpeechEngine();

@JS('webkitSpeechRecognition')
extension type _Recognition._(web.SpeechRecognition _)
    implements web.SpeechRecognition {
  external factory _Recognition();
}

/// Browser speech recognition (Chrome, Edge, Safari).
///
/// The browser is driven directly instead of through the speech_to_text
/// plugin because the plugin (a) glues every partial result together, which
/// repeats words on phones, and (b) only accepts status listeners the first
/// time any page in the app uses it, which left later pages with a mic button
/// that did nothing.
class WebSpeechEngine implements SpeechEngine {
  web.SpeechRecognition? _recognition;
  Timer? _restart;

  /// Bumped for every browser session so events from old ones are ignored.
  int _session = 0;
  final List<String> _finished = [];
  String _current = '';
  bool _stopping = false;
  VoiceIssue? _issue;
  int _failedStarts = 0;

  late void Function() _onListening;
  late void Function() _onSpeech;
  late void Function(String) _onText;
  late void Function(VoiceIssue?) _onEnd;

  static bool get _supported =>
      web.window.hasProperty('webkitSpeechRecognition'.toJS).toDart;

  /// Phones misbehave in continuous mode, so they get one short session per
  /// phrase, restarted by [_ended] until the learner is finished.
  static final bool _isPhone = () {
    final nav = web.window.navigator;
    return RegExp('Android|iPhone|iPad|iPod').hasMatch(nav.userAgent) ||
        // iPadOS calls itself a Mac.
        (nav.userAgent.contains('Macintosh') && nav.maxTouchPoints > 1);
  }();

  @override
  void start({
    required void Function() onListening,
    required void Function() onSpeech,
    required void Function(String transcript) onText,
    required void Function(VoiceIssue? issue) onEnd,
  }) {
    cancel();
    _onListening = onListening;
    _onSpeech = onSpeech;
    _onText = onText;
    _onEnd = onEnd;
    _finished.clear();
    _current = '';
    _stopping = false;
    _issue = null;
    _failedStarts = 0;

    if (!_supported) {
      onEnd(VoiceIssue.unsupported);
      return;
    }
    _open();
  }

  void _open() {
    final session = ++_session;
    final opened = Stopwatch()..start();
    bool stale() => session != _session;

    final recognition = _Recognition();
    _recognition = recognition;
    recognition.lang = 'en-IN';
    recognition.interimResults = true;
    recognition.continuous = !_isPhone;
    recognition.maxAlternatives = 1;

    recognition.onstart = ((web.Event _) {
      if (!stale()) _onListening();
    }).toJS;
    recognition.onspeechstart = ((web.Event _) {
      if (!stale()) _onSpeech();
    }).toJS;
    recognition.onresult = ((web.SpeechRecognitionEvent event) {
      if (stale()) return;
      final results = event.results;
      _current = joinPhrases([
        for (var i = 0; i < results.length; i++)
          results.item(i).item(0).transcript,
      ], cumulative: _isPhone);
      _onText(_transcript);
    }).toJS;
    recognition.onerror = ((web.SpeechRecognitionErrorEvent event) {
      if (!stale()) _issue = _issueFor(event.error) ?? _issue;
    }).toJS;
    recognition.onend = ((web.Event _) {
      if (!stale()) _ended(opened.elapsedMilliseconds);
    }).toJS;

    try {
      recognition.start();
    } catch (_) {
      _issue = VoiceIssue.failed;
      _finish();
    }
  }

  /// Browsers end a session on their own after a pause. Unless the learner is
  /// finished, carry straight on so slow readers are not cut off.
  void _ended(int lastedMs) {
    _recognition = null;
    if (_current.isNotEmpty) _finished.add(_current);
    _current = '';
    if (_stopping || _issue != null) return _finish();

    _failedStarts = lastedMs < 400 ? _failedStarts + 1 : 0;
    if (_failedStarts >= 4) {
      _issue = VoiceIssue.failed;
      return _finish();
    }
    _restart = Timer(const Duration(milliseconds: 60), _open);
  }

  void _finish() {
    final issue = _issue;
    cancel();
    _onEnd(issue);
  }

  String get _transcript => joinPhrases([..._finished, _current]);

  static VoiceIssue? _issueFor(String error) => switch (error) {
        // Both are part of normal use: silence, and our own restarts.
        'no-speech' || 'aborted' => null,
        'not-allowed' || 'service-not-allowed' => VoiceIssue.blocked,
        'audio-capture' => VoiceIssue.noMicrophone,
        'network' => VoiceIssue.offline,
        _ => VoiceIssue.failed,
      };

  @override
  void stop() {
    _stopping = true;
    final recognition = _recognition;
    if (recognition == null) {
      _finish(); // Between two sessions: nothing left to wait for.
    } else {
      recognition.stop();
    }
  }

  @override
  void cancel() {
    _session++;
    _restart?.cancel();
    _restart = null;
    _recognition?.abort();
    _recognition = null;
  }
}
