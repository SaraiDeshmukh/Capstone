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
  final longer = a.length <= b.length ? b : a;

  List<int> prev = List<int>.generate(shorter.length + 1, (i) => i);
  List<int> curr = List<int>.filled(shorter.length + 1, 0);

  for (int i = 1; i <= longer.length; i++) {
    curr[0] = i;
    for (int j = 1; j <= shorter.length; j++) {
      final cost = longer[i - 1] == shorter[j - 1] ? 0 : 1;
      curr[j] = _min3(
        curr[j - 1] + 1, // insertion
        prev[j] + 1, // deletion
        prev[j - 1] + cost, // substitution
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
List<String> speechWords(String text) =>
    text
        .toLowerCase()
        .replaceAll(RegExp(r'[-–—/]'), ' ')
        .replaceAll(RegExp(r"[^a-z0-9\s]"), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => _numberWords[w] ?? w)
        .toList();

const _numberWords = {
  '0': 'zero',
  '1': 'one',
  '2': 'two',
  '3': 'three',
  '4': 'four',
  '5': 'five',
  '6': 'six',
  '7': 'seven',
  '8': 'eight',
  '9': 'nine',
  '10': 'ten',
  '11': 'eleven',
  '12': 'twelve',
  '13': 'thirteen',
  '14': 'fourteen',
  '15': 'fifteen',
  '16': 'sixteen',
  '17': 'seventeen',
  '18': 'eighteen',
  '19': 'nineteen',
  '20': 'twenty',
  '30': 'thirty',
  '40': 'forty',
  '50': 'fifty',
  '60': 'sixty',
  '70': 'seventy',
  '80': 'eighty',
  '90': 'ninety',
  '100': 'hundred',
};

/// Which words of [target] were spoken, in order.
///
/// Words are aligned rather than compared position by position, so one
/// skipped, repeated or extra word only costs that word and not everything
/// read after it.
///
/// Default threshold of 0.75 means a word needs to be ≥75% similar to count
/// as correct — forgiving of minor pronunciation/transcription errors.
List<bool> fuzzyMatches(
  List<String> target,
  List<String> spoken, {
  double threshold = 0.75,
}) {
  // Longest common subsequence, then walk back to see which words are in it.
  final best = List.generate(
    target.length + 1,
    (_) => List<int>.filled(spoken.length + 1, 0),
  );
  bool same(int i, int j) => wordSimilarity(target[i], spoken[j]) >= threshold;
  for (var i = 1; i <= target.length; i++) {
    for (var j = 1; j <= spoken.length; j++) {
      final skip =
          best[i - 1][j] > best[i][j - 1] ? best[i - 1][j] : best[i][j - 1];
      final take = same(i - 1, j - 1) ? best[i - 1][j - 1] + 1 : 0;
      best[i][j] = take > skip ? take : skip;
    }
  }
  final heard = List<bool>.filled(target.length, false);
  var i = target.length, j = spoken.length;
  while (i > 0 && j > 0) {
    if (best[i][j] == best[i - 1][j]) {
      i--;
    } else if (best[i][j] == best[i][j - 1]) {
      j--;
    } else {
      heard[i - 1] = true;
      i--;
      j--;
    }
  }
  return heard;
}

/// Counts how many words of [target] were spoken, in order.
int countFuzzyMatches(
  List<String> target,
  List<String> spoken, {
  double threshold = 0.75,
}) => fuzzyMatches(target, spoken, threshold: threshold).where((w) => w).length;

/// True if [answer] contains one of [keywords]. Small spelling or hearing
/// slips in longer words are forgiven: these questions are about understanding.
bool mentionsAny(String answer, List<String> keywords) {
  final words = speechWords(answer);
  return keywords.any((keyword) {
    final wanted = speechWords(keyword);
    return wanted.isNotEmpty &&
        wanted.every(
          (w) => words.any(
            (said) =>
                said == w || (w.length > 3 && wordSimilarity(said, w) >= 0.75),
          ),
        );
  });
}
