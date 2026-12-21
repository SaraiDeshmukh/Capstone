/// String-similarity helpers used by speech-scoring logic.
///
/// Levenshtein distance gives a fair, order-aware edit distance between two
/// strings.  [wordSimilarity] converts that into a 0.0–1.0 score so that
/// "elefant" ≈ 0.78 of "elephant" instead of 0/1.
library string_similarity;

/// Classic Levenshtein edit distance (insertions, deletions, substitutions).
int levenshteinDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  // Use two rows to keep memory O(min(|a|,|b|)).
  final shorter = a.length <= b.length ? a : b;
  final longer  = a.length <= b.length ? b : a;

  List<int> prev = List<int>.generate(shorter.length + 1, (i) => i);
  List<int> curr = List<int>.filled(shorter.length + 1, 0);

  for (int i = 1; i <= longer.length; i++) {
    curr[0] = i;
    for (int j = 1; j <= shorter.length; j++) {
      final cost = longer[i - 1] == shorter[j - 1] ? 0 : 1;
      curr[j] = _min3(
        curr[j - 1] + 1,     // insertion
        prev[j] + 1,         // deletion
        prev[j - 1] + cost,  // substitution
      );
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }

  return prev[shorter.length];
}

int _min3(int a, int b, int c) => a < b ? (a < c ? a : c) : (b < c ? b : c);

/// Returns a 0.0–1.0 similarity score for two words.
/// 1.0 = identical, 0.0 = nothing in common.
double wordSimilarity(String a, String b) {
  if (a == b) return 1.0;
  if (a.isEmpty && b.isEmpty) return 1.0;
  if (a.isEmpty || b.isEmpty) return 0.0;
  final maxLen = a.length > b.length ? a.length : b.length;
  return 1.0 - levenshteinDistance(a, b) / maxLen;
}

/// Splits a passage or a transcript into comparable words: lower case, no
/// punctuation, and with small numbers spelled out, because speech
/// recognition writes "6" where a child reads "six".
List<String> speechWords(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[-–—/]'), ' ')
    .replaceAll(RegExp(r"[^a-z0-9\s]"), '')
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => _numberWords[w] ?? w)
    .toList();

const _numberWords = {
  '0': 'zero', '1': 'one', '2': 'two', '3': 'three', '4': 'four',
  '5': 'five', '6': 'six', '7': 'seven', '8': 'eight', '9': 'nine',
  '10': 'ten', '11': 'eleven', '12': 'twelve', '13': 'thirteen',
  '14': 'fourteen', '15': 'fifteen', '16': 'sixteen', '17': 'seventeen',
  '18': 'eighteen', '19': 'nineteen', '20': 'twenty', '30': 'thirty',
  '40': 'forty', '50': 'fifty', '60': 'sixty', '70': 'seventy',
  '80': 'eighty', '90': 'ninety', '100': 'hundred',
};

/// Counts how many words of [target] were spoken, in order.
///
/// Words are aligned rather than compared position by position, so one
/// skipped, repeated or extra word only costs that word and not everything
/// read after it.
///
/// Default threshold of 0.75 means a word needs to be ≥75% similar to count
/// as correct — forgiving of minor pronunciation/transcription errors.
int countFuzzyMatches(
  List<String> target,
  List<String> spoken, {
  double threshold = 0.75,
}) {
  // Longest common subsequence, keeping one row at a time.
  var previous = List<int>.filled(spoken.length + 1, 0);
  for (final word in target) {
    final row = List<int>.filled(spoken.length + 1, 0);
    for (var j = 1; j <= spoken.length; j++) {
      final skip = previous[j] > row[j - 1] ? previous[j] : row[j - 1];
      final take = wordSimilarity(word, spoken[j - 1]) >= threshold
          ? previous[j - 1] + 1
          : 0;
      row[j] = take > skip ? take : skip;
    }
    previous = row;
  }
  return previous.last;
}
