// Checks every question in the app. If you add or change a question and a
// child could never get it right, one of these tests says which one it is.
//
// Run them with: flutter test

import 'dart:io';

import 'package:first_app/data/model/cefr_data.dart';
import 'package:first_app/data/pictures.dart';
import 'package:flutter_test/flutter_test.dart';

const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
const easy = ['A1', 'A2'];

void main() {
  /// Runs [check] on every item and lists all the ones with a problem.
  void every<T>(
    String name,
    List<T> items,
    String Function(T) show,
    bool Function(T) check,
  ) {
    test(name, () {
      final bad = [
        for (final i in items)
          if (!check(i)) show(i),
      ];
      expect(bad, isEmpty, reason: 'Fix these:\n${bad.join('\n')}');
    });
  }

  /// Enough questions for a full round on every level, and none of them twice.
  void enough<T>(
    String name,
    List<T> items,
    String Function(T) level,
    String Function(T) text,
    int round,
  ) {
    test('$name: enough on every level', () {
      for (final l in levels) {
        final count = items.where((i) => level(i) == l).length;
        expect(count >= round, isTrue, reason: '$l has only $count');
      }
      expect(items.every((i) => levels.contains(level(i))), isTrue);
    });
    test('$name: nothing twice', () {
      final seen = <String>{};
      final twice = [
        for (final i in items)
          if (!seen.add('${level(i)} ${text(i)}')) text(i),
      ];
      expect(twice, isEmpty, reason: twice.join('\n'));
    });
  }

  bool different(List<String> options) =>
      options.map((o) => o.toLowerCase()).toSet().length == options.length;
  bool sentence(String s) => RegExp(r'[.!?”]$').hasMatch(s);
  Iterable<String> words(String s) =>
      RegExp(r"[a-z’-]+").allMatches(s.toLowerCase()).map((m) => m[0]!);

  group('Stories', () {
    enough('Stories', cefrActivities, (q) => q.level, (q) => q.passage, 8);
    every(
      'a word from the answer list is in the story',
      cefrActivities,
      (q) => q.passage,
      (q) {
        final story = words(q.passage).join(' ');
        return q.expectedKeywords.any((k) => story.contains(k.toLowerCase()));
      },
    );
    every(
      'the question ends with a question mark',
      cefrActivities,
      (q) => q.question,
      (q) => q.question.endsWith('?'),
    );
  });

  group('True or False', () {
    enough(
      'True or False',
      trueFalseItems,
      (q) => q.level,
      (q) => q.sentence + q.statement,
      15,
    );
    every(
      'the statement is not a copy of the story',
      trueFalseItems,
      (q) => q.sentence,
      (q) => q.sentence != q.statement,
    );
    test('about as many true as false', () {
      for (final l in levels) {
        final all = trueFalseItems.where((q) => q.level == l);
        final share = all.where((q) => q.isTrue).length / all.length;
        expect(share > 0.33 && share < 0.67, isTrue, reason: '$l: $share');
      }
    });
  });

  group('What Happens Next?', () {
    enough(
      'What Happens Next?',
      whatHappensNextQuestions,
      (q) => q.level,
      (q) => q.snippet,
      10,
    );
    every(
      'the right ending is one of three',
      whatHappensNextQuestions,
      (q) => q.snippet,
      (q) =>
          q.options.length == 3 &&
          different(q.options) &&
          q.options.contains(q.correct),
    );
  });

  group('Same or Opposite?', () {
    enough(
      'Same or Opposite?',
      synAntQuestions,
      (q) => q.level,
      (q) => '${q.type} ${q.word}',
      15,
    );
    every(
      'the answer is one of four, and not the word itself',
      synAntQuestions,
      (q) => q.word,
      (q) =>
          q.options.length == 4 &&
          different(q.options) &&
          q.options.contains(q.answer) &&
          !q.options.contains(q.word) &&
          (q.type == 'synonym' || q.type == 'antonym'),
    );
    // Pairs that appear as the right answer somewhere are also right when the
    // same word turns up with other options.
    final right = <String, Set<String>>{};
    for (final q in synAntQuestions) {
      right.putIfAbsent('${q.type} ${q.word}', () => {}).add(q.answer);
      right.putIfAbsent('${q.type} ${q.answer}', () => {}).add(q.word);
    }
    every(
      'only one option is right',
      synAntQuestions,
      (q) => '${q.word}: ${q.options}',
      (q) {
        final known = right['${q.type} ${q.word}']!;
        return q.options.where(known.contains).length == 1;
      },
    );
  });

  group('Verb Hero', () {
    enough(
      'Verb Hero',
      verbHeroQuestions,
      (q) => q.level,
      (q) => q.sentence,
      15,
    );
    every(
      'one gap, and the answer is one of four',
      verbHeroQuestions,
      (q) => q.sentence,
      (q) =>
          '___'.allMatches(q.sentence).length == 1 &&
          q.options.length == 4 &&
          different(q.options) &&
          q.options.contains(q.answer),
    );
  });

  group('Match the Word', () {
    enough('Match the Word', matchWordItems, (q) => q.level, (q) => q.word, 15);
    every(
      'the word is one of four',
      matchWordItems,
      (q) => q.word,
      (q) =>
          q.answer == q.word &&
          q.options.length == 4 &&
          q.options.toSet().length == 4 &&
          q.options.contains(q.word),
    );
  });

  group('Spelling', () {
    enough('Spelling', spellingTasks, (q) => q.level, (q) => q.answer, 15);
    every('the letters fit the gaps', spellingTasks, (q) => q.prompt, (q) {
      final shown = q.gappedWord;
      if (!shown.contains('_') || shown.length != q.answer.length) return false;
      for (var i = 0; i < shown.length; i++) {
        if (shown[i] != '_' && shown[i] != q.answer[i]) return false;
      }
      return !q.fullSentence.contains('_') &&
          q.missingLetters.length == '_'.allMatches(q.prompt).length;
    });
  });

  group('Word Jumble', () {
    enough('Word Jumble', jumbleTasks, (q) => q.level, (q) => q.text, 12);
    every(
      'starts with a capital, ends with a mark, and is long enough',
      jumbleTasks,
      (q) => q.text,
      (q) =>
          q.correctOrder.length >= 3 &&
          q.text[0] == q.text[0].toUpperCase() &&
          RegExp(r'[.!?]$').hasMatch(q.text),
    );
  });

  group('Fix the Sentence', () {
    enough(
      'Fix the Sentence',
      fixSentenceQuestions,
      (q) => q.level,
      (q) => q.sentence,
      15,
    );
    every(
      'the wrong word is there exactly once',
      fixSentenceQuestions,
      (q) => q.sentence,
      (q) =>
          q.words.where((w) => FixSentenceItem.bare(w) == q.wrong).length == 1,
    );
    every(
      'the options differ and changing the word changes the sentence',
      fixSentenceQuestions,
      (q) => q.sentence,
      (q) =>
          different([q.wrong, q.right, ...q.otherOptions]) ||
          // Only a capital letter is wrong in some of them.
          q.fixedSentence != q.sentence,
    );
  });

  group('Missing Marks', () {
    enough(
      'Missing Marks',
      punctuationItems,
      (q) => q.level,
      (q) => q.sentenceWithBlanks,
      15,
    );
    every(
      'one entry for every gap',
      punctuationItems,
      (q) => q.sentenceWithBlanks,
      (q) =>
          '__'.allMatches(q.sentenceWithBlanks).length ==
              q.correctPunctuation.length &&
          q.correctPunctuation.every(
            (m) => RegExp(r'''^[.,?!'":;()\-]{1,4}$''').hasMatch(m),
          ) &&
          !q.fullSentence.contains('_'),
    );
  });

  group('Tongue Twisters', () {
    enough('Tongue Twisters', tongueTwisters, (q) => q.level, (q) => q.text, 6);
    every(
      'ends like a sentence',
      tongueTwisters,
      (q) => q.text,
      (q) => sentence(q.text),
    );
  });

  group('Flashcards', () {
    enough('Flashcards', flashcards, (q) => q.level, (q) => q.word, 10);
    every(
      'the meaning does not give the word away',
      flashcards,
      (q) => q.word,
      (q) => !words(q.definition).contains(q.word.toLowerCase()),
    );
    every(
      'Levels 1 and 2 have a picture on every card',
      flashcards.where((q) => easy.contains(q.level)).toList(),
      (q) => q.word,
      (q) => pictureFor(q.word) != null,
    );
  });

  group('Word of the Day', () {
    test('nothing twice', () {
      expect(dailyWords.map((w) => w.word).toSet().length, dailyWords.length);
    });
    every(
      'the meaning does not give the word away',
      dailyWords,
      (w) => w.word,
      (w) => !words(w.meaning).contains(w.word),
    );
  });

  test('every picture is there', () {
    final missing = [
      for (final word in kPictures.keys)
        if (!File(pictureFor(word)!).existsSync()) word,
    ];
    expect(missing, isEmpty, reason: '$missing');
  });

  test('British spelling everywhere', () {
    const american = {
      'color',
      'colors',
      'colorful',
      'favorite',
      'center',
      'gray',
      'mom',
      'neighbor',
      'neighbors',
      'traveled',
      'traveling',
      'canceled',
      'jewelry',
      'pajamas',
      'soccer',
      'theater',
      'organize',
      'recognize',
      'apologize',
      'apologized',
      'practicing',
      'honor',
      'flavor',
      'behavior',
      'cozy',
      'marvelous',
      'tranquility',
      'skillful',
      'plow',
      'math',
    };
    final text = [
      for (final q in cefrActivities) '${q.passage} ${q.question}',
      for (final q in trueFalseItems) '${q.sentence} ${q.statement}',
      for (final q in whatHappensNextQuestions)
        '${q.snippet} ${q.options.join(' ')}',
      for (final q in synAntQuestions) '${q.word} ${q.options.join(' ')}',
      for (final q in verbHeroQuestions) '${q.sentence} ${q.options.join(' ')}',
      for (final q in matchWordItems) q.word,
      for (final q in spellingTasks) q.fullSentence,
      for (final q in jumbleTasks) q.text,
      for (final q in fixSentenceQuestions) q.fixedSentence,
      for (final q in punctuationItems) q.fullSentence,
      for (final q in tongueTwisters) q.text,
      for (final q in flashcards) '${q.word} ${q.definition} ${q.example}',
      for (final w in dailyWords) '${w.word} ${w.meaning} ${w.example}',
    ];
    final found = [
      for (final t in text)
        if (words(t).any(american.contains)) t,
    ];
    expect(found, isEmpty, reason: found.join('\n'));
  });
}
