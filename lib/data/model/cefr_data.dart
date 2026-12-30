// The shapes of all the questions in ReadFlow. The questions themselves are in
// lib/data/questions, one file for each kind of game, so they are easy to edit.
// `flutter test` checks every question (see test/questions_test.dart).

export '../questions/daily_words.dart';
export '../questions/fix_sentence.dart';
export '../questions/flashcards.dart';
export '../questions/jumble.dart';
export '../questions/match_word.dart';
export '../questions/punctuation.dart';
export '../questions/reading.dart';
export '../questions/spelling.dart';
export '../questions/synonyms.dart';
export '../questions/tongue_twisters.dart';
export '../questions/true_false.dart';
export '../questions/verbs.dart';
export '../questions/what_next.dart';

/// A passage with one question about it.
class CEFRActivity {
  final String passage;
  final String question;

  /// Any one of these words counts as a right answer.
  final List<String> expectedKeywords;
  final String level;

  const CEFRActivity({
    required this.passage,
    required this.question,
    required this.expectedKeywords,
    required this.level,
  });
}

/// A little story and a statement that is true or false.
class TrueFalseItem {
  final String sentence;
  final String statement;
  final bool isTrue;
  final String level;

  const TrueFalseItem({
    required this.sentence,
    required this.statement,
    required this.isTrue,
    required this.level,
  });
}

/// A sentence with letters missing from one word (one _ for each letter).
class SpellingTask {
  final String prompt;
  final String answer;
  final String level;

  const SpellingTask({
    required this.prompt,
    required this.answer,
    required this.level,
  });

  static final RegExp _gapped = RegExp(r"[A-Za-z']*_[A-Za-z_]*");

  /// The word as the child sees it, for example `d_g`.
  String get gappedWord => _gapped.firstMatch(prompt)?.group(0) ?? answer;

  /// The missing letters, in order.
  List<String> get missingLetters {
    final word = gappedWord;
    return [
      for (var i = 0; i < word.length; i++)
        if (word[i] == '_') answer[i],
    ];
  }

  /// The sentence with the whole word in place.
  String get fullSentence => prompt.replaceFirst(gappedWord, answer);

  /// The sentence with a line where the word goes, for spelling it from scratch.
  String get sentenceWithoutWord => prompt.replaceFirst(gappedWord, '_____');
}

/// A sentence whose words get mixed up.
class JumbleTask {
  final String text;
  final String level;

  const JumbleTask.sentence(this.text, {required this.level});

  List<String> get correctOrder => text.split(' ');
}

/// A word to learn, with its meaning and an example.
class Flashcard {
  final String word;
  final String definition;
  final String example;
  final String level;

  const Flashcard({
    required this.word,
    required this.definition,
    required this.example,
    required this.level,
  });
}

/// The word for one day.
class DailyWord {
  final String word;
  final String meaning;
  final String example;
  final bool hard;

  const DailyWord(this.word, this.meaning, this.example, {required this.hard});
}

/// Which word means the same (synonym) or the opposite (antonym)?
class SynAntQuestion {
  final String word;
  final String type;
  final String answer;
  final List<String> options;
  final String level;

  const SynAntQuestion({
    required this.word,
    required this.type,
    required this.answer,
    required this.options,
    required this.level,
  });

  bool get isOpposite => type == 'antonym';
}

/// A sentence with the verb missing (___).
class VerbHeroItem {
  final String sentence;
  final String answer;
  final List<String> options;
  final String level;

  const VerbHeroItem({
    required this.sentence,
    required this.answer,
    required this.options,
    required this.level,
  });
}

/// A word to listen to and find.
class MatchWordItem {
  final String word;
  final List<String> options;
  final String answer;
  final String level;

  const MatchWordItem({
    required this.word,
    required this.options,
    required this.answer,
    required this.level,
  });
}

/// A sentence with exactly one wrong word.
class FixSentenceItem {
  final String sentence;
  final String wrong;
  final String right;
  final List<String> otherOptions;
  final String level;

  const FixSentenceItem({
    required this.sentence,
    required this.wrong,
    required this.right,
    required this.otherOptions,
    required this.level,
  });

  List<String> get words => sentence.split(' ');

  /// The word without the full stop, comma or other mark stuck to its end.
  static String bare(String word) => word.replaceFirst(RegExp(r'[.,!?]+$'), '');

  /// The place of the wrong word in [words].
  int get wrongIndex => words.indexWhere((w) => bare(w) == wrong);

  String get fixedSentence {
    final all = words;
    final i = wrongIndex;
    all[i] = all[i].replaceFirst(wrong, right);
    return all.join(' ');
  }
}

/// A little story that stops before the end.
class WhatHappensNextQuestion {
  final String snippet;
  final String correct;
  final List<String> options;
  final String level;

  const WhatHappensNextQuestion({
    required this.snippet,
    required this.correct,
    required this.options,
    required this.level,
  });
}

/// A sentence with gaps (__) where the punctuation goes.
class PunctuationItem {
  final String sentenceWithBlanks;

  /// One entry for each gap. An entry with two marks accepts either of them.
  final List<String> correctPunctuation;
  final String level;

  const PunctuationItem({
    required this.sentenceWithBlanks,
    required this.correctPunctuation,
    required this.level,
  });

  bool accepts(int gap, String mark) => correctPunctuation[gap].contains(mark);

  /// The finished sentence, using the first accepted mark for each gap.
  String get fullSentence {
    var text = sentenceWithBlanks;
    for (final marks in correctPunctuation) {
      text = text.replaceFirst(RegExp(r' ?__'), marks[0]);
    }
    return text;
  }
}

class TongueTwister {
  final String text;
  final String level;

  const TongueTwister({required this.text, required this.level});
}
