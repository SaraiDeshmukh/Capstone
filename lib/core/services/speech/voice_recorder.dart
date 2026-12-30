import 'dart:async';

import 'speech_engine.dart';
import 'speech_engine_native.dart'
    if (dart.library.js_interop) 'speech_engine_web.dart';

export 'speech_engine.dart' show VoiceIssue;

enum VoiceState {
  idle,

  /// Waiting for the browser, usually for the learner to tap "Allow".
  starting,

  /// The microphone is live.
  listening,

  /// Stopped; waiting for the last words.
  finishing,
}

/// One microphone button's worth of behaviour, shared by every activity that
/// asks a learner to speak.
///
/// Pages create one, rebuild in [onChanged], and mark the answer in
/// [onFinished]. [onFinished] is only called when words were heard; otherwise
/// [issue] says what went wrong, so silence is never marked as a wrong answer.
class VoiceRecorder {
  VoiceRecorder({
    required this.onChanged,
    required this.onFinished,
    SpeechEngine? engine,
    this.finishLimit = const Duration(milliseconds: 2500),
  }) : _engine = engine ?? createSpeechEngine();

  final void Function() onChanged;
  final void Function(String transcript) onFinished;
  final SpeechEngine _engine;

  /// How long to wait for the last words. Some browsers never confirm that
  /// they stopped.
  final Duration finishLimit;

  /// Long enough for a child to pause between words.
  static const pauseLimit = Duration(seconds: 5);
  static const silenceLimit = Duration(seconds: 12);
  static const recordingLimit = Duration(minutes: 2);

  VoiceState _state = VoiceState.idle;
  String _text = '';
  VoiceIssue? _issue;
  Timer? _ticker;
  Timer? _stopGuard;
  Completer<void>? _done;
  final Stopwatch _clock = Stopwatch();
  Duration? _firstHeard;
  Duration _lastHeard = Duration.zero;

  VoiceState get state => _state;
  bool get isActive => _state != VoiceState.idle;

  /// Everything heard so far in this recording.
  String get text => _text;
  VoiceIssue? get issue => _issue;

  /// True once the microphone has picked up a voice.
  bool get hasHeardVoice => _firstHeard != null;
  Duration get elapsed => _clock.elapsed;

  /// Time spent actually speaking, without the silence at either end.
  Duration get spokenFor {
    final first = _firstHeard;
    if (first == null) return Duration.zero;
    final spoken = _lastHeard - first;
    return spoken < const Duration(seconds: 1)
        ? const Duration(seconds: 1)
        : spoken;
  }

  void start() {
    if (isActive) return;
    _state = VoiceState.starting;
    _text = '';
    _issue = null;
    _firstHeard = null;
    _lastHeard = Duration.zero;
    _clock
      ..stop()
      ..reset();
    _done = Completer<void>();
    onChanged();
    _engine.start(
      onListening: _onListening,
      onSpeech: _onSpeech,
      onText: _onText,
      onEnd: _finish,
    );
  }

  /// Stops recording. Completes once the last words are in and marked.
  Future<void> stop() async {
    if (_state == VoiceState.starting) {
      cancel();
      onChanged();
      return;
    }
    if (_state == VoiceState.listening) {
      _state = VoiceState.finishing;
      onChanged();
      _stopGuard = Timer(finishLimit, () {
        _engine.cancel();
        _finish(null);
      });
      _engine.stop();
    }
    await _done?.future;
  }

  /// Drops the recording and its text without marking anything.
  void cancel() {
    if (isActive) _engine.cancel();
    _text = '';
    _issue = null;
    _settle();
  }

  void dispose() => cancel();

  void _onListening() {
    if (_state != VoiceState.starting) return;
    _state = VoiceState.listening;
    _clock.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    onChanged();
  }

  void _onSpeech() {
    if (_state != VoiceState.listening) return;
    _lastHeard = _clock.elapsed;
    if (_firstHeard != null) return;
    _firstHeard = _lastHeard;
    onChanged();
  }

  void _onText(String transcript) {
    if (!isActive || transcript == _text) return;
    _firstHeard ??= _clock.elapsed;
    _lastHeard = _clock.elapsed;
    _text = transcript;
    onChanged();
  }

  void _tick() {
    if (_state != VoiceState.listening) return;
    final now = _clock.elapsed;
    final limit = _text.isEmpty ? silenceLimit : pauseLimit;
    if (now - _lastHeard >= limit || now >= recordingLimit) {
      stop();
    } else {
      onChanged();
    }
  }

  void _finish(VoiceIssue? issue) {
    if (!isActive) return;
    _issue = issue ?? (_text.trim().isEmpty ? VoiceIssue.noSpeech : null);
    _state = VoiceState.idle;
    if (_issue == null) onFinished(_text);
    onChanged();
    _settle();
  }

  void _settle() {
    _state = VoiceState.idle;
    _clock.stop();
    _ticker?.cancel();
    _stopGuard?.cancel();
    final done = _done;
    if (done != null && !done.isCompleted) done.complete();
  }
}
