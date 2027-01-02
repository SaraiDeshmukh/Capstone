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
    required this.about,
    required this.minutes,
    required this.intro,
    this.introSeconds = 5,
    required this.maxXp,
    required this.questions,
    this.needsMic = false,
  });

  /// The name in saved results. Never change it, or children lose their
  /// history with this game.
  final String savedName;

  /// The name children see.
  final String title;
  final SkillCategory skill;

  /// A key in lib/data/pictures.dart.
  final String picture;

  /// One short line for the list of activities.
  final String about;

  /// About how long a round takes.
  final int minutes;

  /// What Flo says before the game: one or two short, cheerful sentences.
  final String intro;

  /// How long Flo's recording of [intro] is.
  final double introSeconds;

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
    about: 'Listen to a sentence, then read it out loud.',
    minutes: 5,
    intro: "I read it first. Then you read it back to me. Ready, superstar?",
    introSeconds: 5.04,
    maxXp: 20,
    questions: 8,
    needsMic: true,
  );
  static const punctuation = ActivityInfo(
    savedName: 'Punctuation & Expression',
    title: 'Punctuation & Expression',
    skill: SkillCategory.ReadingFluency,
    picture: 'act_punct',
    about: 'Put the dots and marks back in the sentence.',
    minutes: 7,
    intro: 'Uh-oh! The dots and marks have run away. Can you put them back?',
    introSeconds: 4.27,
    maxXp: 20,
    questions: 15,
  );
  static const tongueTwisters = ActivityInfo(
    savedName: 'Tongue Twister Challenge',
    title: 'Tongue Twister Challenge',
    skill: SkillCategory.ReadingFluency,
    picture: 'act_twist',
    about: 'Say silly sentences as fast as you can.',
    minutes: 3,
    intro:
        "Say these silly sentences out loud. Don't get your tongue in a knot!",
    introSeconds: 5.06,
    maxXp: 20,
    questions: 6,
    needsMic: true,
  );
  static const storySnippets = ActivityInfo(
    savedName: 'Story Snippets',
    title: 'Story Snippets',
    skill: SkillCategory.Comprehension,
    picture: 'act_story',
    about: 'Read a tiny story and answer a question.',
    minutes: 6,
    intro: 'Read a tiny story with me. Then answer one little question!',
    introSeconds: 4.66,
    maxXp: 25,
    questions: 10,
  );
  static const trueFalse = ActivityInfo(
    savedName: 'True or False',
    title: 'True or False',
    skill: SkillCategory.Comprehension,
    picture: 'act_tf',
    about: 'Read a story. Is it true or false?',
    minutes: 5,
    intro:
        "Read the story like a detective. Then tell me: is it true, or is it false?",
    introSeconds: 5.83,
    maxXp: 25,
    questions: 15,
  );
  static const whatNext = ActivityInfo(
    savedName: 'What Happens Next?',
    title: 'What Happens Next?',
    skill: SkillCategory.Comprehension,
    picture: 'act_next',
    about: 'Guess what happens next in the story.',
    minutes: 4,
    intro: 'Oh no, the story stops too soon! Can you guess what happens next?',
    introSeconds: 4.58,
    maxXp: 25,
    questions: 12,
  );
  static const flashcards = ActivityInfo(
    savedName: 'Flashcard Explorer',
    title: 'Flashcard Explorer',
    skill: SkillCategory.Vocabulary,
    picture: 'act_flash',
    about: 'Learn new words with pictures.',
    minutes: 5,
    intro:
        'Meet ten new words! Tap each card to flip it, then beat my quick quiz.',
    introSeconds: 5.33,
    maxXp: 25,
    questions: 10,
  );
  static const wordOfTheDay = ActivityInfo(
    savedName: 'Word of the Day',
    title: 'Word of the Day',
    skill: SkillCategory.Vocabulary,
    picture: 'act_wotd',
    about: 'One new word every day, with a little quiz.',
    minutes: 3,
    intro: 'A shiny new word is waiting for you every day!',
    maxXp: 25,
    questions: 1,
  );
  static const synonyms = ActivityInfo(
    savedName: 'Synonym & Antonym Match',
    title: 'Synonym / Antonym Match',
    skill: SkillCategory.Vocabulary,
    picture: 'act_syn',
    about: 'Find words that mean the same, or the opposite.',
    minutes: 5,
    intro: 'Some words are twins. Some words are opposites. Can you spot them?',
    introSeconds: 4.34,
    maxXp: 25,
    questions: 15,
  );
  static const fillBlanks = ActivityInfo(
    savedName: 'Fill in the Blanks',
    title: 'Fill in the Blanks',
    skill: SkillCategory.Spelling,
    picture: 'act_fill',
    about: 'Put the missing letters back in the word.',
    minutes: 5,
    intro:
        'Some letters fell out of the words! Tap the right ones to pop them back in.',
    introSeconds: 5.64,
    maxXp: 15,
    questions: 15,
  );
  static const matchWord = ActivityInfo(
    savedName: 'Match the Word',
    title: 'Match the Word',
    skill: SkillCategory.Spelling,
    picture: 'act_match',
    about: 'Listen to a word and find it.',
    minutes: 5,
    intro: 'Big ears on! I say a word, and you find it.',
    introSeconds: 3.74,
    maxXp: 15,
    questions: 15,
  );
  static const jumbledSpelling = ActivityInfo(
    savedName: 'Jumbled Spelling',
    title: 'Jumbled Spelling',
    skill: SkillCategory.Spelling,
    picture: 'act_jspell',
    about: 'Put the mixed-up letters in order.',
    minutes: 4,
    intro:
        'Oops! I dropped the letters and they got all mixed up. Can you spell the word?',
    introSeconds: 5.45,
    maxXp: 15,
    questions: 12,
  );
  static const wordJumble = ActivityInfo(
    savedName: 'Word Jumble',
    title: 'Word Jumble',
    skill: SkillCategory.Grammar,
    picture: 'act_jumble',
    about: 'Put the mixed-up words in order.',
    minutes: 6,
    intro: 'This sentence got all shaken up! Tap the words in the right order.',
    introSeconds: 5.09,
    maxXp: 15,
    questions: 12,
  );
  static const fixSentence = ActivityInfo(
    savedName: 'Fix the Sentence',
    title: 'Fix the Sentence',
    skill: SkillCategory.Grammar,
    picture: 'act_fix',
    about: 'Find the wrong word and fix it.',
    minutes: 5,
    intro: 'One cheeky word is wrong in every sentence. Find it and fix it!',
    introSeconds: 5.09,
    maxXp: 15,
    questions: 15,
  );
  static const verbHero = ActivityInfo(
    savedName: 'Verb Hero',
    title: 'Verb Hero',
    skill: SkillCategory.Grammar,
    picture: 'act_verb',
    about: 'Pick the doing word that fits.',
    minutes: 5,
    intro:
        'Every sentence needs a hero: the doing word! Pick the right one to save the day.',
    introSeconds: 5.81,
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
                  about: '',
                  minutes: 0,
                  intro: '',
                  maxXp: 0,
                  questions: 0,
                ),
          )
          .title;
}
