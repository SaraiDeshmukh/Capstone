import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';


class JumbledSpellingPage extends StatefulWidget {
  const JumbledSpellingPage({super.key});

  @override
  State<JumbledSpellingPage> createState() => _JumbledSpellingPageState();
}

class _JumbledSpellingPageState extends State<JumbledSpellingPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  List<SpellingTask> levelWords = [];
  int correctInARow = 0;
  int score = 0;
  int currentIndex = 0;
  int totalAttempts = 0;
  List<String> shuffledLetters = [];
  List<String?> placedLetters = [];
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  bool showLevelUp = false;
  late AnimationController _starController;

  @override
  void initState() {
    super.initState();
    currentLevel = UserSession.cefrLevel;
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _loadNewQuestionSet();
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _loadNewQuestionSet() {
    final pool =
        spellingTasks.where((w) => w.level == currentLevel).toList()..shuffle();
    levelWords = pool.take(10).toList();
    currentIndex = 0;
    correctInARow = 0;
    score = 0;
    _loadCurrentWord();
  }

  void _loadCurrentWord() {
    final word = levelWords[currentIndex].answer;
    shuffledLetters = word.split('')..shuffle();
    placedLetters = List.filled(word.length, null);
    showFeedback = false;
    correct = false;
  }

  void _checkAnswer() {
     totalAttempts++; // ✅ Every time user checks
    final answer = levelWords[currentIndex].answer;
    final userInput = placedLetters.map((e) => e ?? '').join();
    final isCorrect = userInput == answer;

    setState(() {
      showFeedback = true;
      correct = isCorrect;
    });

    if (isCorrect) {
      correctInARow++;
      score++;
      _starController.forward(from: 0);
      if (correctInARow >= 10) showLevelUp = true;
    } else {
      correctInARow = 0;
    }
  }

  void _retry() {
    setState(() {
      placedLetters = List.filled(placedLetters.length, null);
      showFeedback = false;
    });
  }

  void _nextQuestion() {
    setState(() {
      if (currentIndex < levelWords.length - 1) {
        currentIndex++;
        _loadCurrentWord();
      } else {
        _loadNewQuestionSet();
      }
    });
  }

void _handleLevelUp() async {
  final idx = cefrLevels.indexOf(currentLevel);
  if (idx < cefrLevels.length - 1) {
    // ✅ Log progress BEFORE level up
    await logActivityProgress(
      activity: 'Jumbled Spelling',
      category: 'Spelling',
      wpm: 0,
      correct: score,
      total: totalAttempts,
      level: currentLevel,
    );
final result = ActivityResult(
      activityName: 'Jumbled Spelling',
      category: SkillCategory.Spelling,
      pointsScored: score,
      totalPoints: totalAttempts,
    );
   await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
    final newLevel = cefrLevels[idx + 1];
    setState(() {
      currentLevel = newLevel;
      correctInARow = 0;
      score = 0;
      totalAttempts = 0;
      showLevelUp = false;
    });

    await UserSession.setCefrLevel(newLevel);
    UserSession.cefrLevel = newLevel;
    _loadNewQuestionSet();
  }
}


  @override
  Widget build(BuildContext context) {
    if (showLevelUp) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFC77DFF),
          title: Text('Level Up!', style: GoogleFonts.leagueSpartan()),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("🎉 Great job!", style: TextStyle(fontSize: 22)),
                const SizedBox(height: 12),
                Text(
                  "You've advanced to level $currentLevel!",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _handleLevelUp,
                  child: const Text("Continue"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            'Jumbled Spelling ($currentLevel)',
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unscramble the letters to spell the word!\n\nDrag letters into the blank in the correct order.',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final task = levelWords[currentIndex];
    final placedSet = placedLetters.whereType<String>().toList();
    final remainingLetters = [...shuffledLetters];
    for (var l in placedSet) {
      remainingLetters.remove(l);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Jumbled Spelling ($currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'Drag the letters to form the correct word!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  task.prompt,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: List.generate(placedLetters.length, (index) {
                    return DragTarget<String>(
                      onAcceptWithDetails: (details) {
                        setState(() => placedLetters[index] = details.data);
                      },
                      builder: (context, _, __) {
                        return GestureDetector(
                          onTap:
                              () => setState(() => placedLetters[index] = null),
                          child: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color:
                                  placedLetters[index] != null
                                      ? Colors.teal.shade100
                                      : Colors.white,
                              border: Border.all(color: Colors.black),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              placedLetters[index] ?? '',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children:
                      remainingLetters.map((letter) {
                        return Draggable<String>(
                          data: letter,
                          feedback: Material(
                            color: Colors.transparent,
                            child: _letterTile(letter),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.4,
                            child: _letterTile(letter),
                          ),
                          child: _letterTile(letter),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 24),
                if (!showFeedback)
                  ElevatedButton(
                    onPressed: _checkAnswer,
                    child: const Text('Check'),
                  ),
                if (showFeedback) ...[
                  AnimatedBuilder(
                    animation: _starController,
                    builder:
                        (context, child) => Transform.scale(
                          scale: 1.0 + (_starController.value * 0.5),
                          child: Icon(
                            correct ? Icons.star : Icons.cancel,
                            color: correct ? Colors.yellow : Colors.red,
                            size: 48,
                          ),
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    correct ? 'Great job!' : 'Oops! Try again.',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  if (!correct)
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _nextQuestion,
                    child: const Text('Next'),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Score: $score | Streak: $correctInARow'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _letterTile(String letter) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.teal.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        letter,
        style: const TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
