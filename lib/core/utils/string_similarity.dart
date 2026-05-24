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

/// Counts how many words in [spoken] are at least [threshold] similar
/// to the corresponding positional word in [target].
///
/// Default threshold of 0.75 means a word needs to be ≥75% similar to count
/// as correct — forgiving of minor pronunciation/transcription errors.
int countFuzzyMatches(
  List<String> target,
  List<String> spoken, {
  double threshold = 0.75,
}) {
  int matched = 0;
  final limit = spoken.length < target.length ? spoken.length : target.length;
  for (int i = 0; i < limit; i++) {
    if (wordSimilarity(target[i], spoken[i]) >= threshold) matched++;
  }
  return matched;
}
