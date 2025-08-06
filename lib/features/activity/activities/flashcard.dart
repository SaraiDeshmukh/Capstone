import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';


class FlashcardExplorer extends StatefulWidget {
  const FlashcardExplorer({super.key});

  @override
  State<FlashcardExplorer> createState() => _FlashcardExplorerState();
}

class _FlashcardExplorerState extends State<FlashcardExplorer>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  String currentLevel = UserSession.cefrLevel;

  bool inQuizMode = false;
  int quizIndex = 0;
  int correctAnswers = 0;
  int streak = 0;
  int totalAttempts = 0;
  bool showIntro = true;
  bool showLevelUp = false;
  bool showBack = false;
  bool showFeedback = false;
  bool lastAnswerCorrect = false;

  List<Map<String, dynamic>> quizQuestions = [];
  List<Flashcard> currentCards = [];
  List<String> levelOrder = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  final FlutterTts tts = FlutterTts();

  late AnimationController _flipController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_flipController);
    _loadFlashcards();
  }

  void _loadFlashcards() {
    currentCards =
        flashcards.where((f) => f.level == currentLevel).toList()..shuffle();
    currentIndex = 0;
    inQuizMode = false;
    correctAnswers = 0;
    streak = 0;
    showBack = false;
  }

  void _speak(String text) async {
    await tts.setLanguage("en-US");
    await tts.setPitch(1.0);
    await tts.speak(text);
  }

  void _nextCard() {
    setState(() {
      showBack = false;
      _flipController.reset();
      if (currentIndex + 1 >= currentCards.length) {
        _startQuiz();
      } else {
        currentIndex++;
      }
    });
  }

  void _previousCard() {
    setState(() {
      showBack = false;
      _flipController.reset();
      if (currentIndex > 0) {
        currentIndex--;
      }
    });
  }

  void _startQuiz() {
    final allOptions = flashcards.map((f) => f.definition).toSet().toList();
    final random = Random();

    quizQuestions =
        currentCards.map((card) {
          final options = <String>{card.definition};
          while (options.length < 4) {
            final candidate = allOptions[random.nextInt(allOptions.length)];
            options.add(candidate);
          }

          final shuffledOptions = options.toList()..shuffle();

          return {
            'word': card.word,
            'correct': card.definition,
            'options': shuffledOptions,
          };
        }).toList();

    quizQuestions.shuffle();
    quizIndex = 0;
    correctAnswers = 0;
    streak = 0;
    showFeedback = false;
    setState(() {
      inQuizMode = true;
    });
  }

  void _answerQuiz(String selected) {
    final correct = quizQuestions[quizIndex]['correct'];
    final isCorrect = selected == correct;
     totalAttempts++;
    setState(() {
      lastAnswerCorrect = isCorrect;
      showFeedback = true;
      if (isCorrect) {
        correctAnswers++;
        streak++;
        if (streak >= 5) {
          showLevelUp = true;
        } else {
          Future.delayed(const Duration(seconds: 2), () {
            setState(() {
              quizIndex++;
              showFeedback = false;
            });
          });
        }
      } else {
        streak = 0;
      }
    });
  }

  void _retryQuiz() {
    setState(() {
      showFeedback = false;
    });
  }

  void _nextQuizQuestion() {
    setState(() {
      quizIndex++;
      showFeedback = false;
    });
  }

void _levelUp() {
  int idx = levelOrder.indexOf(currentLevel);
  if (idx < levelOrder.length - 1) {
    final nextLevel = levelOrder[idx + 1];

    setState(() async {
      // ✅ Log progress BEFORE changing level
      await logActivityProgress(
        activity: 'Flashcard Explorer',
        category: 'Vocabulary',
        correct: correctAnswers,
        total: totalAttempts,
        level: currentLevel,
        wpm: 0,
      );
      
      final result = ActivityResult(
      activityName: 'Flashcard Explorer',
      category: SkillCategory.Vocabulary,
      pointsScored: correctAnswers,
      totalPoints: totalAttempts,
    );
   await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }

      // ✅ Update CEFR level
      currentLevel = nextLevel;
      await UserSession.setCefrLevel(currentLevel);
      UserSession.cefrLevel = currentLevel;

      // ✅ Reset state
      totalAttempts = 0;
      correctAnswers = 0;
      streak = 0;
      showLevelUp = false;
      _loadFlashcards();
    });
  }
}


  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Widget _buildPinkCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 600, minHeight: 200),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD6E8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            'Flashcard Explorer',
            style: GoogleFonts.leagueSpartan(color: Colors.black),
          ),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: _buildPinkCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Learn new words through flashcards and quiz yourself! Tap the flashcards to see the meaning and usage of the word.',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text('Start Activity'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (showLevelUp) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            '🎉 Level Up!',
            style: GoogleFonts.leagueSpartan(color: Colors.black),
          ),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: _buildPinkCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Fantastic!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "You've advanced to level ${levelOrder[levelOrder.indexOf(currentLevel) + 1]}!",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _levelUp,
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Flashcard Explorer (Level $currentLevel)',
          style: GoogleFonts.leagueSpartan(color: Colors.black),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: inQuizMode ? _buildQuizUI() : _buildFlashcardUI(),
      ),
    );
  }

  Widget _buildFlashcardUI() {
    final card = currentCards[currentIndex];

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              if (_flipController.isAnimating) return;
              if (showBack) {
                _flipController.reverse();
              } else {
                _flipController.forward();
              }
              setState(() => showBack = !showBack);
            },
            child: AnimatedBuilder(
              animation: _flipController,
              builder: (context, child) {
                final isBackVisible = _flipController.value >= 0.5;
                return Transform(
                  alignment: Alignment.center,
                  transform:
                      Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(math.pi * _flipController.value),
                  child: Container(
                    width: 300,
                    height: 180,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD6E8),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 8),
                      ],
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child:
                            isBackVisible
                                ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.rotationY(math.pi),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        card.definition,
                                        style: const TextStyle(fontSize: 18),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Example: ${card.example}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                                : Text(
                                  card.word,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed:
                () =>
                    _speak("${card.word}. ${card.definition}. ${card.example}"),
            icon: const Icon(Icons.volume_up),
            label: const Text("Hear the word"),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _previousCard,
                child: const Text('Previous'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(onPressed: _nextCard, child: const Text('Next')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuizUI() {
    final question = quizQuestions[quizIndex];
    final correct = question['correct'];

    return Center(
      child: _buildPinkCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'What is the meaning of "${question['word']}"?',
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (!showFeedback)
              ...question['options'].map<Widget>(
                (opt) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: ElevatedButton(
                    onPressed: () => _answerQuiz(opt),
                    child: Text(opt),
                  ),
                ),
              ),
            if (showFeedback) ...[
              Icon(
                lastAnswerCorrect ? Icons.star : Icons.cancel,
                color: lastAnswerCorrect ? Colors.yellow : Colors.red,
                size: 48,
              ),
              const SizedBox(height: 10),
              Text(
                lastAnswerCorrect
                    ? 'Great job! You got it right!'
                    : 'Try again!',
                style: TextStyle(
                  fontSize: 18,
                  color: lastAnswerCorrect ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (!lastAnswerCorrect)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _retryQuiz,
                      child: const Text('Retry'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _nextQuizQuestion,
                      child: const Text('Next'),
                    ),
                  ],
                ),
            ],
            const SizedBox(height: 20),
            Text(
              'Score: $correctAnswers | Streak: $streak',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
