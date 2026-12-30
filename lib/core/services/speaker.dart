import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/voice_clips.dart';
import '../theme/ds.dart';
import 'voice/voice_engine.dart';
import 'voice/voice_engine_native.dart'
    if (dart.library.js_interop) 'voice/voice_engine_web.dart';

/// The one voice of the app. Every page speaks through this, so a new
/// sentence always stops the one before it.
///
/// Flo's own lines are recordings ([kVoiceClips]). Any other text is read by
/// the best voice that the device has.
class Speaker {
  Speaker({VoiceEngine? engine}) : _engine = engine ?? createVoiceEngine();

  static final Speaker instance = Speaker().._load();

  static const _rateKey = 'ttsRate';
  static const _autoKey = 'readQuestionsAloud';
  static const _floKey = 'floTalks';

  static const slow = 0.25;
  static const normal = 0.38;
  static const fast = 0.55;

  final VoiceEngine _engine;

  /// Goes up with everything that is said, so an older text knows it is over.
  int _turn = 0;

  /// The text being spoken right now, or null.
  final ValueNotifier<String?> saying = ValueNotifier(null);

  /// Where the voice is in [saying]: the start and end of the current word.
  final ValueNotifier<(int, int)> place = ValueNotifier((0, 0));

  /// The reading speed, remembered on this device.
  final ValueNotifier<double> rate = ValueNotifier(normal);

  /// Read every question out loud as it appears.
  final ValueNotifier<bool> autoRead = ValueNotifier(false);

  /// Flo says what to do when a game opens, without a tap on the speaker.
  final ValueNotifier<bool> floTalks = ValueNotifier(true);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    rate.value = prefs.getDouble(_rateKey) ?? rate.value;
    autoRead.value = prefs.getBool(_autoKey) ?? autoRead.value;
    floTalks.value = prefs.getBool(_floKey) ?? floTalks.value;
  }

  Future<void> say(String text) => sayAll([text]);

  /// Says [lines] one after the other.
  Future<void> sayAll(List<String> lines) async {
    final turn = ++_turn;
    _engine.stop();
    for (final line in lines) {
      // The first line starts before anything is awaited: phones only allow
      // sound that follows a tap straight away.
      place.value = (0, 0);
      saying.value = line;
      try {
        await _sayLine(line, turn);
      } catch (e) {
        debugPrint('Speaker: $e');
      }
      if (turn != _turn) return;
    }
    _quiet();
  }

  Future<void> _sayLine(String line, int turn) async {
    if (kVoiceClips[line] case final clip?) {
      final speed =
          rate.value < normal
              ? 0.85
              : rate.value > normal
              ? 1.15
              : 1.0;
      final played = await _engine.play('assets/voice/$clip.mp3', speed: speed);
      if (played || turn != _turn) return;
    }
    await _engine.read(
      line,
      rate: rate.value,
      onWord: (start, end) {
        if (turn == _turn) place.value = (start, end);
      },
    );
  }

  void _quiet() {
    saying.value = null;
    place.value = (0, 0);
  }

  Future<void> stop() async {
    _turn++;
    _engine.stop();
    _quiet();
  }

  Future<void> setRate(double value) async {
    rate.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_rateKey, value);
  }

  Future<void> setAutoRead(bool value) async {
    autoRead.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoKey, value);
  }

  Future<void> setFloTalks(bool value) async {
    floTalks.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_floKey, value);
  }
}

/// A round speaker button that reads a text aloud. Tapping it again stops.
class SpeakButton extends StatefulWidget {
  const SpeakButton(
    String this.text, {
    super.key,
    this.size = 48,
    this.label = 'Read it to me',
    this.color = AppColors.sky,
    this.auto = false,
  }) : lines = null;

  /// Reads several lines, one after the other.
  const SpeakButton.all(
    List<String> this.lines, {
    super.key,
    this.size = 48,
    this.label = 'Read it to me',
    this.color = AppColors.sky,
    this.auto = false,
  }) : text = null;

  final String? text;
  final List<String>? lines;
  final double size;
  final String label;
  final Color color;

  /// Starts by itself when it appears, as long as Flo may talk.
  final bool auto;

  @override
  State<SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends State<SpeakButton> {
  List<String> get _lines => widget.lines ?? [widget.text!];

  @override
  void initState() {
    super.initState();
    _startByItself();
  }

  @override
  void didUpdateWidget(SpeakButton old) {
    super.didUpdateWidget(old);
    if (widget.text != old.text) _startByItself();
  }

  void _startByItself() {
    if (!widget.auto) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Speaker.instance.floTalks.value) {
        Speaker.instance.sayAll(_lines);
      }
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: Speaker.instance.saying,
    builder: (_, saying, __) {
      final on = _lines.contains(saying);
      return RoundIconButton(
        on ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: widget.size,
        color: on ? AppColors.sun : widget.color,
        label: on ? 'Stop reading' : widget.label,
        onTap:
            () =>
                on ? Speaker.instance.stop() : Speaker.instance.sayAll(_lines),
      );
    },
  );
}

/// Tortoise, normal or rabbit speed.
class SpeedPicker extends StatelessWidget {
  const SpeedPicker({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: Speaker.instance.rate,
    builder:
        (_, rate, __) => Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: [
            for (final (label, value) in const [
              ('Slow', Speaker.slow),
              ('Normal', Speaker.normal),
              ('Fast', Speaker.fast),
            ])
              Pressable(
                label: '$label voice',
                selected: (rate - value).abs() < 0.01,
                onTap: () => Speaker.instance.setRate(value),
                builder:
                    (_, pressed) => PopBox(
                      radius: AppRadius.full,
                      depth: 3,
                      pressed: pressed,
                      minHeight: 46,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      color:
                          (rate - value).abs() < 0.01
                              ? AppColors.sun
                              : AppColors.surface,
                      child: Text(
                        label,
                        style: AppText.body(16, w: FontWeight.w800),
                      ),
                    ),
              ),
          ],
        ),
  );
}
