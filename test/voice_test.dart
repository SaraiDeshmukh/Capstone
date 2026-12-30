// Checks Flo's voice: the recordings, the choice of a device voice, and that
// one text never talks through another.

import 'dart:async';
import 'dart:io';

import 'package:first_app/core/services/speaker.dart';
import 'package:first_app/core/services/voice/voice_engine.dart';
import 'package:first_app/data/flo_lines.dart';
import 'package:first_app/data/voice_clips.dart';
import 'package:first_app/features/activity/activity_info.dart';
import 'package:first_app/features/assessment/assessment_score.dart';
import 'package:flutter_test/flutter_test.dart';

/// Remembers what it was asked to say, and speaks until [finish].
class FakeVoice implements VoiceEngine {
  final log = <String>[];
  bool recordingsWork = true;
  Completer<bool>? _job;

  Future<bool> _start(String what) {
    log.add(what);
    return (_job = Completer<bool>()).future;
  }

  @override
  Future<bool> play(String asset, {required double speed}) =>
      recordingsWork ? _start('play $asset') : Future.value(false);

  @override
  Future<void> read(
    String text, {
    required double rate,
    required void Function(int start, int end) onWord,
  }) => _start('read $text');

  @override
  void stop() {
    if (_job case final job? when !job.isCompleted) {
      log.add('stop');
      job.complete(false);
    }
  }

  Future<void> finish() async {
    _job!.complete(true);
    await pumpEventQueue();
  }
}

void main() {
  group('Recordings', () {
    test('every instruction is recorded', () {
      final lines = [
        ...FloLines.all,
        for (final part in AssessmentPart.values) part.intro,
        for (final game in Activities.all)
          if (game != Activities.wordOfTheDay) game.intro,
      ];
      expect(
        lines.where((line) => !kVoiceClips.containsKey(line)),
        isEmpty,
        reason: 'Run tool/voice/record.py after changing what Flo says.',
      );
    });

    test('every recording exists, and none is left over', () {
      final files = {
        for (final file in Directory('assets/voice').listSync())
          if (file.path.endsWith('.mp3'))
            file.uri.pathSegments.last.replaceAll('.mp3', ''),
      };
      expect(files, kVoiceClips.values.toSet());
    });
  });

  group('The voice of the device', () {
    String best(List<(String, String)> voices) =>
        voices
            .reduce(
              (a, b) => voiceScore(b.$1, b.$2) > voiceScore(a.$1, a.$2) ? b : a,
            )
            .$1;

    test('is Indian when there is one', () {
      expect(
        best([
          ('Samantha', 'en-US'),
          ('Daniel', 'en-GB'),
          ('Google UK English Female', 'en-GB'),
          ('Google हिन्दी', 'hi-IN'),
          ('Rishi', 'en-IN'),
        ]),
        'Rishi',
      );
      expect(
        best([
          ('Microsoft Ravi - English (India)', 'en-IN'),
          ('Microsoft Neerja Online (Natural) - English (India)', 'en-IN'),
          ('Microsoft Heera - English (India)', 'en-IN'),
        ]),
        'Microsoft Neerja Online (Natural) - English (India)',
      );
      // Android writes the language in its own way.
      expect(
        best([('English United States', 'en_US'), ('English India', 'en_IN')]),
        'English India',
      );
    });

    test('is British after that, and always English', () {
      expect(
        best([
          ('Google US English', 'en-US'),
          ('Google UK English Male', 'en-GB'),
          ('Google UK English Female', 'en-GB'),
        ]),
        'Google UK English Female',
      );
      expect(voiceScore('Google हिन्दी', 'hi-IN'), 0);
    });
  });

  group('Speaking', () {
    test('says the lines one after the other', () async {
      final voice = FakeVoice();
      final speaker = Speaker(engine: voice);
      unawaited(speaker.sayAll([FloLines.gap, 'The cat sat.']));
      expect(voice.log, ['play assets/voice/gap.mp3']);
      expect(speaker.saying.value, FloLines.gap);
      await voice.finish();
      expect(voice.log.last, 'read The cat sat.');
      expect(speaker.saying.value, 'The cat sat.');
      await voice.finish();
      expect(speaker.saying.value, isNull);
    });

    test('a new text stops the old one for good', () async {
      final voice = FakeVoice();
      final speaker = Speaker(engine: voice);
      unawaited(speaker.sayAll([FloLines.gap, 'The cat sat.']));
      unawaited(speaker.say('Dog'));
      await pumpEventQueue();
      expect(voice.log, ['play assets/voice/gap.mp3', 'stop', 'read Dog']);
      expect(speaker.saying.value, 'Dog');
      unawaited(speaker.stop());
      await pumpEventQueue();
      expect(voice.log.last, 'stop');
      expect(speaker.saying.value, isNull);
    });

    test('the device reads a line when its recording does not play', () async {
      final voice = FakeVoice()..recordingsWork = false;
      unawaited(Speaker(engine: voice).say(FloLines.gap));
      await pumpEventQueue();
      expect(voice.log, ['read ${FloLines.gap}']);
    });
  });
}
