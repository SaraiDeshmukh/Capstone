import 'package:flutter/material.dart';

import '../../core/local/progressmanager.dart';
import '../../core/theme/ds.dart';

/// Everything about a game except how it is played.
class ActivityInfo {
  const ActivityInfo({
    required this.savedName,
    required this.title,
    required this.skill,
    required this.picture,
    required this.intro,
    required this.maxXp,
    required this.questions,
    this.needsMic = false,
  });

  /// The name in saved results and on grown-up pages. Never change it, or
  /// children lose their history with this game.
  final String savedName;

  /// The name children see.
  final String title;
  final SkillCategory skill;

  /// A key in lib/data/pictures.dart.
  final String picture;

  /// What Flo says before the game: one or two short, cheerful sentences.
  final String intro;

  /// XP for a perfect round.
  final int maxXp;

  /// How many questions one round has.
  final int questions;
  final bool needsMic;

  Color get color => skillColor(skill);
  Color get lightColor => skillLightColor(skill);
}

Color skillColor(SkillCategory skill) => switch (skill) {
  SkillCategory.ReadingFluency => AppColors.sky,
  SkillCategory.Comprehension => AppColors.leaf,
  SkillCategory.Vocabulary => AppColors.sun,
  SkillCategory.Spelling => AppColors.salmon,
  SkillCategory.Grammar => AppColors.lilac,
};

Color skillLightColor(SkillCategory skill) => switch (skill) {
  SkillCategory.ReadingFluency => AppColors.skyLight,
  SkillCategory.Comprehension => AppColors.leafLight,
  SkillCategory.Vocabulary => AppColors.sunLight,
  SkillCategory.Spelling => AppColors.salmonLight,
  SkillCategory.Grammar => AppColors.lilacLight,
};

Color skillDeepColor(SkillCategory skill) => switch (skill) {
  SkillCategory.ReadingFluency => AppColors.skyDeep,
  SkillCategory.Comprehension => AppColors.leafDeep,
  SkillCategory.Vocabulary => AppColors.sunDeep,
  SkillCategory.Spelling => AppColors.salmonDeep,
  SkillCategory.Grammar => AppColors.lilacDeep,
};

/// All the games, by name.
class Activities {
  Activities._();

  static const readWithMe = ActivityInfo(
    savedName: 'Read With Me',
    title: 'Read with Me',
    skill: SkillCategory.ReadingFluency,
    picture: 'act_read',
    intro: "I read it first. Then you read it back to me. Ready, superstar?",
    maxXp: 20,
    questions: 8,
    needsMic: true,
  );
  static const punctuation = ActivityInfo(
    savedName: 'Punctuation & Expression',
    title: 'Missing Marks',
    skill: SkillCategory.ReadingFluency,
    picture: 'act_punct',
    intro: 'Uh-oh! The dots and marks have run away. Can you put them back?',
    maxXp: 20,
    questions: 15,
  );
  static const tongueTwisters = ActivityInfo(
    savedName: 'Tongue Twister Challenge',
    title: 'Tongue Twisters',
    skill: SkillCategory.ReadingFluency,
    picture: 'act_twist',
    intro:
        "Say these silly sentences out loud. Don't get your tongue in a knot!",
    maxXp: 20,
    questions: 6,
    needsMic: true,
  );
  static const storySnippets = ActivityInfo(
    savedName: 'Story Snippets',
    title: 'Story Snippets',
    skill: SkillCategory.Comprehension,
    picture: 'act_story',
    intro: 'Read a tiny story with me. Then answer one little question!',
    maxXp: 25,
    questions: 10,
  );
  static const trueFalse = ActivityInfo(
    savedName: 'True or False',
    title: 'True or False',
    skill: SkillCategory.Comprehension,
    picture: 'act_tf',
    intro:
        "Read the story like a detective. Then tell me: is it true, or is it false?",
    maxXp: 25,
    questions: 15,
  );
  static const whatNext = ActivityInfo(
    savedName: 'What Happens Next?',
    title: 'What Happens Next?',
    skill: SkillCategory.Comprehension,
    picture: 'act_next',
    intro: 'Oh no, the story stops too soon! Can you guess what happens next?',
    maxXp: 25,
    questions: 12,
  );
  static const flashcards = ActivityInfo(
    savedName: 'Flashcard Explorer',
    title: 'Flashcard Explorer',
    skill: SkillCategory.Vocabulary,
    picture: 'act_flash',
    intro:
        'Meet ten new words! Tap each card to flip it, then beat my quick quiz.',
    maxXp: 25,
    questions: 10,
  );
  static const wordOfTheDay = ActivityInfo(
    savedName: 'Word of the Day',
    title: 'Word of the Day',
    skill: SkillCategory.Vocabulary,
    picture: 'act_wotd',
    intro: 'A shiny new word is waiting for you every day!',
    maxXp: 25,
    questions: 1,
  );
  static const synonyms = ActivityInfo(
    savedName: 'Synonym & Antonym Match',
    title: 'Same or Opposite?',
    skill: SkillCategory.Vocabulary,
    picture: 'act_syn',
    intro: 'Some words are twins. Some words are opposites. Can you spot them?',
    maxXp: 25,
    questions: 15,
  );
  static const fillBlanks = ActivityInfo(
    savedName: 'Fill in the Blanks',
    title: 'Fill in the Blanks',
    skill: SkillCategory.Spelling,
    picture: 'act_fill',
    intro:
        'Some letters fell out of the words! Tap the right ones to pop them back in.',
    maxXp: 15,
    questions: 15,
  );
  static const matchWord = ActivityInfo(
    savedName: 'Match the Word',
    title: 'Match the Word',
    skill: SkillCategory.Spelling,
    picture: 'act_match',
    intro: 'Big ears on! I say a word, and you find it.',
    maxXp: 15,
    questions: 15,
  );
  static const jumbledSpelling = ActivityInfo(
    savedName: 'Jumbled Spelling',
    title: 'Jumbled Spelling',
    skill: SkillCategory.Spelling,
    picture: 'act_jspell',
    intro:
        'Oops! I dropped the letters and they got all mixed up. Can you spell the word?',
    maxXp: 15,
    questions: 12,
  );
  static const wordJumble = ActivityInfo(
    savedName: 'Word Jumble',
    title: 'Word Jumble',
    skill: SkillCategory.Grammar,
    picture: 'act_jumble',
    intro: 'This sentence got all shaken up! Tap the words in the right order.',
    maxXp: 15,
    questions: 12,
  );
  static const fixSentence = ActivityInfo(
    savedName: 'Fix the Sentence',
    title: 'Fix the Sentence',
    skill: SkillCategory.Grammar,
    picture: 'act_fix',
    intro: 'One cheeky word is wrong in every sentence. Find it and fix it!',
    maxXp: 15,
    questions: 15,
  );
  static const verbHero = ActivityInfo(
    savedName: 'Verb Hero',
    title: 'Verb Hero',
    skill: SkillCategory.Grammar,
    picture: 'act_verb',
    intro:
        'Every sentence needs a hero: the doing word! Pick the right one to save the day.',
    maxXp: 15,
    questions: 15,
  );

  static const all = [
    readWithMe,
    tongueTwisters,
    punctuation,
    storySnippets,
    trueFalse,
    whatNext,
    flashcards,
    synonyms,
    wordOfTheDay,
    matchWord,
    fillBlanks,
    jumbledSpelling,
    wordJumble,
    fixSentence,
    verbHero,
  ];

  /// The title children see for a saved name.
  static String titleOf(String savedName) =>
      all
          .firstWhere(
            (a) => a.savedName == savedName,
            orElse:
                () => ActivityInfo(
                  savedName: savedName,
                  title: savedName,
                  skill: SkillCategory.Vocabulary,
                  picture: '',
                  intro: '',
                  maxXp: 0,
                  questions: 0,
                ),
          )
          .title;
}
