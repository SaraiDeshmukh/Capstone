import '../../utils/string_similarity.dart';

/// Why a recording could not be used. Every value has a message the learner
/// can act on (see `VoicePanel`).
enum VoiceIssue {
  /// The browser has no speech recognition (e.g. Firefox).
  unsupported,

  /// Microphone permission was refused.
  blocked,

  /// No microphone is connected, or another app is using it.
  noMicrophone,

  /// The speech service could not be reached.
  offline,

  /// Recording worked but no words were heard.
  noSpeech,

  /// Anything else.
  failed,
}

/// Turns speech into text for one recording at a time.
///
/// An engine keeps listening until [stop] or [cancel] is called or a real
/// error occurs. Deciding *when* to stop is the job of `VoiceRecorder`.
abstract class SpeechEngine {
  /// [onText] always receives the full transcript so far, never a fragment.
  /// [onEnd] fires exactly once, unless [cancel] is called first.
  void start({
    required void Function() onListening,
    required void Function() onSpeech,
    required void Function(String transcript) onText,
    required void Function(VoiceIssue? issue) onEnd,
  });

  /// Finishes gracefully: any last words arrive through onText, then onEnd.
  void stop();

  /// Drops the recording immediately. No further callbacks fire.
  void cancel();
}

/// Joins the phrases a recogniser returned into one transcript.
///
/// Phone browsers often report the same utterance again and again as it grows
/// ("I", "I say", "I say a"). Simply concatenating those is what made one
/// spoken word show up several times. With [cumulative] set, a phrase that
/// repeats and extends the previous one replaces it instead.
String joinPhrases(Iterable<String> phrases, {bool cumulative = false}) {
  final kept = <String>[];
  for (final raw in phrases) {
    final phrase = raw.trim();
    if (phrase.isEmpty) continue;
    if (cumulative && kept.isNotEmpty && _extends(kept.last, phrase)) {
      kept.last = phrase;
    } else {
      kept.add(phrase);
    }
  }
  return kept.join(' ');
}

/// True when [next] is a longer (or equal, or lightly corrected) version of
/// [previous].
bool _extends(String previous, String next) {
  final a = speechWords(previous);
  final b = speechWords(next);
  if (a.isEmpty) return true;
  if (b.length < a.length) return false;
  var same = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] == b[i]) same++;
  }
  // The last word is still being recognised, so it is allowed to change.
  return same >= a.length - 1 && same > 0;
}
