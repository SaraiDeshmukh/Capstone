/// What Flo says to explain a page or a question. These lines are recorded in
/// Flo's own voice, so after changing one it has to be recorded again (see
/// tool/voice).
abstract final class FloLines {
  // When a game asks for the assessment.
  static const levelFirst =
      'You have played this one! Try the assessment next, and I will pick '
      'better questions just for you.';

  // The assessment.
  static const levelWelcome =
      "Try your best at these fun activities! It's okay if you don't get them "
      'all right.';
  static const levelRead =
      'Read each sentence out loud. Flo loves listening to you!';
  static const levelStory = 'Read a tiny story and answer one question.';
  static const levelSpell = 'Some letters fell out. Pop them back in!';
  static const levelOrder = 'Tap the words to build a sentence.';

  // Questions.
  static const answerThis = 'Now answer this:';
  static const whatNext = 'What happens next?';
  static const isItTrue = 'Is this true?';
  static const whatIsIt = 'What is this?';
  static const whichWord = 'Which word means this?';
  static const same = 'Find a word that means the same.';
  static const opposite = 'Find the opposite of this word.';
  static const listenFirst = 'Listen first. Then read it out loud!';
  static const listenThenSay = 'Listen. Then say it out loud!';
  static const oneMark = 'Which mark goes in the box?';
  static const moreMarks = 'Tap the marks that go in the boxes.';
  static const missingLetters = 'Which letters are missing?';
  static const findWord = 'Listen. Then find the word.';
  static const findSpelling = 'Listen. Which one is spelled right?';
  static const mixedLetters = 'Put the letters in the right order.';
  static const mixedWords = 'Tap the words in the right order.';
  static const wrongWord = 'Tap the word that is wrong.';
  static const lookAgain = 'Not that one. Have one more look!';
  static const foundIt = 'You found it! Which word should it be?';
  static const gap = 'Which word fits in the gap?';

  static const all = [
    levelFirst,
    levelWelcome,
    levelRead,
    levelStory,
    levelSpell,
    levelOrder,
    answerThis,
    whatNext,
    isItTrue,
    whatIsIt,
    whichWord,
    same,
    opposite,
    listenFirst,
    listenThenSay,
    oneMark,
    moreMarks,
    missingLetters,
    findWord,
    findSpelling,
    mixedLetters,
    mixedWords,
    wrongWord,
    lookAgain,
    foundIt,
    gap,
  ];
}
