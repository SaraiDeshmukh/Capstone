import 'package:first_app/core/services/speech/speech_engine.dart';
import 'package:first_app/core/utils/string_similarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('joinPhrases', () {
    test('phone browsers repeating a growing phrase give each word once', () {
      expect(
        joinPhrases(['I', 'I say', 'I say a', 'I say a word'], cumulative: true),
        'I say a word',
      );
    });

    test('the last word may be corrected as it is recognised', () {
      expect(
        joinPhrases(['the sun', 'the sunny day'], cumulative: true),
        'the sunny day',
      );
    });

    test('separate phrases are kept and spaced', () {
      expect(joinPhrases(['the cat', ' sat on', 'the mat'], cumulative: true),
          'the cat sat on the mat');
      expect(joinPhrases(['the cat', '', 'the cat']), 'the cat the cat');
    });
  });

  group('speechWords', () {
    test('ignores case and punctuation, and spells out numbers', () {
      expect(speechWords('The train leaves at 6 pm.'),
          ['the', 'train', 'leaves', 'at', 'six', 'pm']);
      expect(speechWords('8 o’clock'), speechWords("eight o'clock"));
      expect(speechWords('face-to-face'), ['face', 'to', 'face']);
      expect(speechWords('  '), isEmpty);
    });
  });

  group('countFuzzyMatches', () {
    int score(String target, String spoken) =>
        countFuzzyMatches(speechWords(target), speechWords(spoken));

    test('a skipped word only costs that word', () {
      expect(score('the big red dog ran home', 'big red dog ran home'), 5);
    });

    test('a repeated or extra word does not break the rest', () {
      expect(score('the big red dog', 'the the big um red dog'), 4);
    });

    test('order matters', () {
      expect(score('one two three', 'three two one'), 1);
    });

    test('near misses count, silence does not', () {
      expect(score('elephants', 'elephant'), 1);
      expect(score('the cat', ''), 0);
    });
  });
}
