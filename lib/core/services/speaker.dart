import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/ds.dart';

/// The one voice of the app. Every page speaks through this, so a new
/// sentence always stops the one before it.
class Speaker {
  Speaker._() {
    _tts.setLanguage('en-IN');
    _tts.setPitch(1.0);
    _tts.setProgressHandler((text, start, end, word) {
      if (saying.value != null) place.value = (start, end);
    });
    _tts.setCompletionHandler(_ended);
    _tts.setCancelHandler(_ended);
    _tts.setErrorHandler((_) => _ended());
    SharedPreferences.getInstance().then((prefs) {
      rate.value = prefs.getDouble(_rateKey) ?? rate.value;
      autoRead.value = prefs.getBool(_autoKey) ?? false;
    });
  }
  static final Speaker instance = Speaker._();

  static const _rateKey = 'ttsRate';
  static const _autoKey = 'readQuestionsAloud';

  static const slow = 0.25;
  static const normal = 0.38;
  static const fast = 0.55;

  final FlutterTts _tts = FlutterTts();

  /// The text being spoken right now, or null.
  final ValueNotifier<String?> saying = ValueNotifier(null);

  /// Where the voice is in [saying]: the start and end of the current word.
  final ValueNotifier<(int, int)> place = ValueNotifier((0, 0));

  /// The reading speed, remembered on this device.
  final ValueNotifier<double> rate = ValueNotifier(normal);

  /// Read every question out loud as it appears.
  final ValueNotifier<bool> autoRead = ValueNotifier(false);

  void _ended() {
    saying.value = null;
    place.value = (0, 0);
  }

  Future<void> say(String text) async {
    try {
      await _tts.stop();
      saying.value = text;
      place.value = (0, 0);
      await _tts.setSpeechRate(rate.value);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Speaker: $e');
      _ended();
    }
  }

  Future<void> stop() async {
    _ended();
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('Speaker: $e');
    }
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
}

/// A round speaker button that reads [text] aloud. Tapping it again stops.
class SpeakButton extends StatelessWidget {
  const SpeakButton(
    this.text, {
    super.key,
    this.size = 48,
    this.label = 'Read it to me',
    this.color = AppColors.sky,
  });
  final String text;
  final double size;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: Speaker.instance.saying,
    builder: (_, saying, __) {
      final on = saying == text;
      return RoundIconButton(
        on ? Icons.stop_rounded : Icons.volume_up_rounded,
        size: size,
        color: on ? AppColors.sun : color,
        label: on ? 'Stop reading' : label,
        onTap: () => on ? Speaker.instance.stop() : Speaker.instance.say(text),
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
