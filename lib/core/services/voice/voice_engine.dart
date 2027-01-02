/// The part of the app that makes sound. Browsers have one and phones another.
abstract class VoiceEngine {
  /// Plays a recording. False when it was not played to the end.
  Future<bool> play(String asset, {required double speed});

  /// Reads [text] with a voice of the device. [onWord] gets the place of every
  /// word in [text] as it is said.
  Future<void> read(
    String text, {
    required double rate,
    required void Function(int start, int end) onWord,
  });

  /// Stops at once.
  void stop();
}

/// How well a voice of the device suits Flo, or 0 when it can't speak English.
/// Flo speaks Indian English, and British English is the closest to that.
int voiceScore(String name, String language) {
  final place = language.toLowerCase().replaceAll('_', '-');
  if (!place.startsWith('en')) return 0;
  final who = name.toLowerCase();
  var score =
      place == 'en-in' || who.contains('india')
          ? 100
          : place == 'en-gb'
          ? 50
          : 20;
  if (RegExp('natural|online|premium|enhanced|google').hasMatch(who)) {
    score += 10; // these sound the most like a person
  }
  if (!isMansVoice(name)) score += 5;
  return score;
}

/// Flo sounds young, so a deep voice is raised a bit more than a light one.
bool isMansVoice(String name) => RegExp(
  r'\b(male|rishi|ravi|prabhat|kunal|rehaan|aarav|arjun|daniel|george|ryan|'
  r'thomas|arthur|oliver|david|mark|james|alex|fred)\b',
).hasMatch(name.toLowerCase());
