// Checks the rules behind scores, levels, words of the day and signing in.

import 'dart:math';

import 'package:first_app/core/local/level_recorder.dart';
import 'package:first_app/core/local/progressmanager.dart';
import 'package:first_app/core/utils/string_similarity.dart';
import 'package:first_app/data/model/cefr_data.dart';
import 'package:first_app/features/activity/activities/punctuation.dart';
import 'package:first_app/features/activity/activities/wordoftheday.dart';
import 'package:first_app/features/activity/shell/round.dart';
import 'package:first_app/features/activity/shell/spelling_board.dart';
import 'package:first_app/features/assessment/assessment_score.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/features/progress/widgets/progress_parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('A round', () {
    test('needs 80% to pass, not every answer in a row', () {
      expect(passScore(15), 12);
      expect(passScore(12), 10);
      expect(passScore(10), 8);
      expect(passScore(8), 7);
      expect(passScore(6), 5);
    });

    test('counts each question once and lists what was missed', () {
      final round = Round(3);
      round.submit(ok: true, answer: 'cat');
      round.submit(ok: false, answer: 'dog'); // a second tap
      expect(round.right, 1);
      round.next();
      round.submit(ok: false, answer: 'dog');
      round.next();
      round.skip();
      expect(round.isLast, isTrue);
      expect(round.right, 1);
      expect(round.counted, 2);
      expect(round.missed, ['dog']);
    });
  });

  group('Find my level', () {
    /// Answers every task as if the child can do the first [can] levels.
    AssessmentScore play(int can) {
      final score = AssessmentScore();
      var asked = 0;
      while (!score.finished) {
        score.add(score.index < can ? 1 : 0);
        asked++;
      }
      expect(asked <= 24, isTrue);
      return score;
    }

    test('gives the level a child can do', () {
      expect(play(0).level, 'A1');
      expect(play(1).level, 'A1');
      expect(play(2).level, 'A2');
      expect(play(3).level, 'B1');
      expect(play(6).level, 'C2');
    });

    test('stops a part after two misses in a row', () {
      final score = AssessmentScore();
      score.add(1);
      score.add(0);
      score.add(0);
      expect(score.part, 1);
      expect(score.index, 0);
      // All six tasks count, also the three that were left out.
      expect(score.possible, 30);
    });

    test('a part without a microphone does not lower the level', () {
      final score = AssessmentScore()..skipPart();
      while (!score.finished) {
        score.add(score.index < 3 ? 1 : 0);
      }
      expect(score.level, 'B1');
    });

    test('can be put away and picked up again', () {
      final score =
          AssessmentScore()
            ..add(1)
            ..add(0.6);
      final copy = AssessmentScore.fromJson(score.toJson());
      expect(copy.toJson(), score.toJson());
    });
  });

  group('Skills', () {
    PlayedRound round(int correct, {String level = 'A1', int total = 15}) =>
        PlayedRound(
          activity: 'Verb Hero',
          skill: SkillCategory.Grammar,
          correct: correct,
          total: total,
          wpm: 0,
          level: level,
          time: DateTime(2027),
        );

    test('only the last five rounds of the level count', () {
      final scores = skillScores([
        for (var i = 0; i < 10; i++) round(0),
        for (var i = 0; i < 5; i++) round(12),
        round(0, level: 'A2'),
        round(0, total: 1),
      ], 'A1');
      final grammar = scores[SkillCategory.Grammar]!;
      expect(grammar.percent, 80);
      expect(grammar.ready, isTrue);
      expect(scores[SkillCategory.Spelling]!.ready, isFalse);
    });
  });

  group('Listening', () {
    test('marks the words that were not heard', () {
      final target = speechWords('The cat sat on the mat.');
      expect(fuzzyMatches(target, speechWords('the cat on the mat')), [
        true,
        true,
        false,
        true,
        true,
        true,
      ]);
      expect(fuzzyMatches(target, []), List.filled(6, false));
    });

    test('accepts an answer in a sentence, and small slips in long words', () {
      expect(mentionsAny('It is on the mat', ['mat']), isTrue);
      expect(mentionsAny('an umbrela', ['umbrella']), isTrue);
      expect(mentionsAny('6 candles', ['six']), isTrue);
      expect(mentionsAny('a cat', ['mat']), isFalse);
      expect(mentionsAny('', ['mat']), isFalse);
    });
  });

  group('Letters', () {
    test('the tray always has the missing letters and a few others', () {
      for (final task in spellingTasks) {
        final tray = letterTray(task.missingLetters, Random(1));
        final left = [...tray];
        for (final letter in task.missingLetters) {
          expect(left.remove(letter), isTrue, reason: task.prompt);
        }
        expect(left.isNotEmpty, isTrue, reason: task.prompt);
        expect(
          left.any(task.missingLetters.contains),
          isFalse,
          reason: task.prompt,
        );
      }
    });

    test('mixed-up letters are never in the right order already', () {
      for (var seed = 0; seed < 50; seed++) {
        expect(mixUp(['o', 'n'], Random(seed)).join(), 'no');
      }
    });

    test('beginners only choose between a full stop and a question mark', () {
      expect(marksForLevel('A1'), ['.', '?']);
    });
  });

  group('Word of the Day', () {
    test('changes every day and is the same all day', () {
      final day = DateTime(2027, 1, 5);
      final word = wordFor(day, hard: false);
      expect(
        wordFor(DateTime(2027, 1, 5, 23, 59), hard: false).word,
        word.word,
      );
      expect(
        wordFor(DateTime(2027, 1, 6), hard: false).word == word.word,
        isFalse,
      );
      expect(wordFor(day, hard: true).hard, isTrue);
    });
  });

  group('Signing in', () {
    test('phone numbers can be typed in any way', () {
      const account = '9876543210@phone.readflow.sarai.quest';
      expect(FirebaseAuthProvider.accountFor('9876543210'), account);
      expect(FirebaseAuthProvider.accountFor(' 98765 43210 '), account);
      expect(FirebaseAuthProvider.accountFor('+91 98765-43210'), account);
      expect(FirebaseAuthProvider.accountFor('098765 43210'), account);
      // Accounts made earlier are still known as phone accounts.
      expect(
        FirebaseAuthProvider.isPhoneAccount('9876543210@readflow.com'),
        isTrue,
      );
    });

    test('email addresses work, and nonsense does not', () {
      expect(
        FirebaseAuthProvider.accountFor(' Mum@Example.com '),
        'mum@example.com',
      );
      expect(FirebaseAuthProvider.accountFor('mum@example'), isNull);
      expect(FirebaseAuthProvider.accountFor('12345'), isNull);
      expect(FirebaseAuthProvider.accountFor('sarai'), isNull);
      expect(FirebaseAuthProvider.accountFor(''), isNull);
    });
  });
}
