import 'package:flutter/material.dart';

import '../services/speech/voice_recorder.dart';
import '../theme/ds.dart';

/// The microphone area used by every speaking activity.
///
/// At each moment it says what is happening and what to do next: how to start,
/// when the browser is asking for permission, that recording is live, what has
/// been heard so far, and how to fix it when something goes wrong.
class VoicePanel extends StatefulWidget {
  const VoicePanel({
    super.key,
    required this.recorder,
    required this.onStart,
    this.prompt = 'Tap the mic, then read aloud',
    this.color = AppColors.lilacDeep,
  });

  final VoiceRecorder recorder;

  /// Called when the learner taps the mic to begin. Should start [recorder].
  final VoidCallback onStart;

  /// What to do, shown before recording starts.
  final String prompt;
  final Color color;

  @override
  State<VoicePanel> createState() => _VoicePanelState();
}

class _VoicePanelState extends State<VoicePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// How long to wait before hinting that nothing can be heard.
  static const _quietHint = Duration(seconds: 5);

  VoiceRecorder get _recorder => widget.recorder;
  bool get _listening => _recorder.state == VoiceState.listening;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(VoicePanel old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  void _syncPulse() {
    if (_listening && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!_listening && _pulse.isAnimating) {
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final issue = _recorder.isActive ? null : _recorder.issue;
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Semantics(liveRegion: true, child: _status()),
          const SizedBox(height: 16),
          _micButton(),
          const SizedBox(height: 10),
          Text(_buttonHint, style: AppText.body(16, color: AppColors.inkSub)),
          if (_listening || _recorder.state == VoiceState.finishing) ...[
            const SizedBox(height: 16),
            _heardSoFar(),
          ],
          if (issue != null) ...[const SizedBox(height: 16), _issueCard(issue)],
        ],
      ),
    );
  }

  // ── Status line ───────────────────────────────────────────────────────────

  Widget _status() => switch (_recorder.state) {
    VoiceState.idle => Text(
      widget.prompt,
      style: AppText.body(19, w: FontWeight.w800),
      textAlign: TextAlign.center,
    ),
    VoiceState.starting => Text(
      'If your browser asks to use the microphone, tap “Allow”.',
      style: AppText.body(15, color: AppColors.ink, w: FontWeight.w600),
      textAlign: TextAlign.center,
    ),
    VoiceState.listening => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.error, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Recording  ${_clock(_recorder.elapsed)}',
            style: AppText.body(17, color: AppColors.error, w: FontWeight.w700),
          ),
        ],
      ),
    ),
    VoiceState.finishing => Text(
      'Checking what you said…',
      style: AppText.body(15, color: AppColors.ink, w: FontWeight.w600),
    ),
  };

  static String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  // ── Button ────────────────────────────────────────────────────────────────

  String get _buttonHint => switch (_recorder.state) {
    VoiceState.idle => 'Tap to start',
    VoiceState.starting => 'Tap to cancel',
    VoiceState.listening => 'Tap when you have finished',
    VoiceState.finishing => 'One moment',
  };

  void _onTap() {
    switch (_recorder.state) {
      case VoiceState.idle:
        widget.onStart();
      case VoiceState.starting:
      case VoiceState.listening:
        _recorder.stop();
      case VoiceState.finishing:
        break;
    }
  }

  Widget _micButton() {
    final busy =
        _recorder.state == VoiceState.starting ||
        _recorder.state == VoiceState.finishing;
    final color = _listening ? AppColors.error : widget.color;
    return Semantics(
      button: true,
      label: switch (_recorder.state) {
        VoiceState.idle => 'Start recording',
        VoiceState.starting => 'Cancel recording',
        VoiceState.listening => 'Stop recording',
        VoiceState.finishing => 'Checking your answer',
      },
      excludeSemantics: true,
      onTap: _onTap,
      child: ScaleTransition(
        scale: Tween(
          begin: 1.0,
          end: 1.10,
        ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
        child: GestureDetector(
          onTap: _onTap,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child:
                busy
                    ? const Padding(
                      padding: EdgeInsets.all(28),
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    )
                    : Icon(
                      _listening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
          ),
        ),
      ),
    );
  }

  // ── Live transcript ───────────────────────────────────────────────────────

  Widget _heardSoFar() {
    final text = _recorder.text;
    final quiet = !_recorder.hasHeardVoice && _recorder.elapsed >= _quietHint;
    final message =
        text.isNotEmpty
            ? text
            : quiet
            ? "I can't hear you yet. Move closer to the microphone and speak a little louder."
            : _recorder.hasHeardVoice
            ? 'I can hear you. Keep going!'
            : "I'm listening. Start speaking!";
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (text.isNotEmpty) ...[
            Text('I heard', style: AppText.body(16, color: AppColors.inkSub)),
            const SizedBox(height: 4),
          ],
          Text(
            message,
            style: AppText.body(
              18,
              color: text.isEmpty ? AppColors.inkSub : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  // ── Problems ──────────────────────────────────────────────────────────────

  Widget _issueCard(VoiceIssue issue) {
    final (icon, title, fix) = switch (issue) {
      VoiceIssue.unsupported => (
        Icons.public_off_rounded,
        "This browser can't listen",
        'Open ReadFlow in Chrome, Edge or Safari to use the speaking activities.',
      ),
      VoiceIssue.blocked => (
        Icons.mic_off_rounded,
        'The microphone is blocked',
        'Ask a grown-up to help. Tap the lock or settings icon beside the '
            'web address, set Microphone to “Allow”, then reload the page.',
      ),
      VoiceIssue.noMicrophone => (
        Icons.mic_off_rounded,
        'No microphone found',
        'Ask a grown-up to check that a microphone is connected and that no '
            'other app is using it. Then try again.',
      ),
      VoiceIssue.offline => (
        Icons.wifi_off_rounded,
        "I can't listen without the internet",
        'Check that you are online and try again. If it keeps happening, '
            'use Chrome or Edge.',
      ),
      VoiceIssue.noSpeech => (
        Icons.hearing_disabled_rounded,
        "I didn't hear anything",
        'Wait for the red “Recording” label, then speak clearly, close to '
            'the microphone. This did not count as a try.',
      ),
      VoiceIssue.failed => (
        Icons.error_outline_rounded,
        'Something went wrong with the microphone',
        'Tap the mic to try again. If it still fails, reload the page.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sunLight,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: AppColors.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.head(18)),
                  const SizedBox(height: 4),
                  Text(fix, style: AppText.body(16, color: AppColors.ink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
