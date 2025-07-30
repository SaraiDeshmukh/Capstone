import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class WordJumbleExpandedPage extends StatefulWidget {
  const WordJumbleExpandedPage({super.key});

  @override
  State<WordJumbleExpandedPage> createState() => _WordJumbleExpandedPageState();
}

class _WordJumbleExpandedPageState extends State<WordJumbleExpandedPage>
    with SingleTickerProviderStateMixin {
  String currentLevel = UserSession.cefrLevel;
  List<String> currentWords = [];
  List<String> originalOrder = [];
  List<String> selectedWords = [];
  List<String> _usedWords = [];
  String feedback = '';
  bool isCorrect = false;
  int score = 0;
  int streak = 0;
  bool showIntro = true;
  bool showLevelUp = false;
  bool showConfetti = false;
  Timer? _timer;
  int _timeLeft = 30;
  int totalAttempts = 0; // NEW: to count total questions attempted
  bool _hasSubmitted = false;
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    _timer?.cancel();
    _timeLeft = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft == 0) {
        timer.cancel();
        setState(() {
          feedback = 'Time’s up!';
          streak = 0;
          _hasSubmitted = true;
        });
      } else {
        setState(() {
          _timeLeft--;
        });
      }
    });
  }

  void loadNewTask() {
    final available =
        jumbleTasks.where((j) => j.level == currentLevel).toList()..shuffle();
    final task = available.first;

    setState(() {
      originalOrder = task.correctOrder;
      currentWords = List<String>.from(task.words)..shuffle();
      selectedWords.clear();
      _usedWords.clear();
      feedback = '';
      isCorrect = false;
      _hasSubmitted = false;
      showIntro = false;
    });
    startTimer();
  }

void checkAnswer() {
  _timer?.cancel();
  bool correct = listEquals(selectedWords, originalOrder);
  totalAttempts++; // NEW: count every submission

  setState(() {
    isCorrect = correct;
    _hasSubmitted = true;
    feedback = correct ? 'Great job! You got it right!' : 'Try again!';
    if (correct) {
      score++;
      streak++;
      _iconController.forward(from: 0);
      if (streak >= 10) {
        showConfetti = true;
        Future.delayed(const Duration(seconds: 3), () {
          setState(() {
            showConfetti = false;
            showLevelUp = true;
          });
        });
      }
    } else {
      streak = 0;
      _iconController.forward(from: 0);
    }
  });
}


void upgradeLevel() {
  _timer?.cancel();
  final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  int currentIndex = levels.indexOf(currentLevel);

  if (currentIndex < levels.length - 1) {
    setState(() async {
      // 🔁 Log progress BEFORE changing level
      await logActivityProgress(
        activity: 'Word Jumble',
        category: 'Grammar',
        wpm: 0, // not applicable
        correct: score,
        total: totalAttempts,
        level: currentLevel,
      );
final result = ActivityResult(
      activityName: 'Word Jumble',
      category: SkillCategory.Grammar,
      pointsScored: score,
      totalPoints: totalAttempts,
    );
    UserProgressManager().addResult(result);

   
    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
      // 🔄 Upgrade level
      currentLevel = levels[currentIndex + 1];
      await UserSession.setCefrLevel(currentLevel);
      UserSession.cefrLevel = currentLevel;

      // 🔄 Reset state
      score = 0;
      streak = 0;
      totalAttempts = 0;
      showLevelUp = false;
      showIntro = true;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    if (showConfetti) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        body: Center(
          child: Lottie.asset(
            'assets/confetti.json',
            repeat: false,
            width: 300,
            height: 300,
          ),
        ),
      );
    }

    if (showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            'Word Jumble ($currentLevel)',
            style: GoogleFonts.leagueSpartan(),
          ),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB5E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Rearrange the words to form a meaningful sentence in 30 seconds!",
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: loadNewTask,
                  child: const Text("Start Activity"),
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
          title: Text('Level Up!', style: GoogleFonts.leagueSpartan()),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB5E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🎉 Awesome work!", style: TextStyle(fontSize: 22)),
                const SizedBox(height: 12),
                Text(
                  "You've advanced to level $currentLevel!",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: upgradeLevel,
                  child: const Text("Continue"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final availableWords =
        currentWords.where((w) => !_usedWords.contains(w)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Word Jumble ($currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB5E8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '⏱ Time Left: $_timeLeft seconds',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children:
                          availableWords.map((word) {
                            return Draggable<String>(
                              data: word,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(
                                      255,
                                      75,
                                      224,
                                      209,
                                    ),
                                    border: Border.all(color: Colors.black),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    word,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(
                                      255,
                                      75,
                                      224,
                                      209,
                                    ),
                                    border: Border.all(color: Colors.black),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    word,
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    75,
                                    224,
                                    209,
                                  ),
                                  border: Border.all(color: Colors.black),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  word,
                                  style: const TextStyle(color: Colors.black),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: List.generate(originalOrder.length, (index) {
                        final word =
                            index < selectedWords.length
                                ? selectedWords[index]
                                : '';
                        return DragTarget<String>(
                          builder: (context, candidateData, rejectedData) {
                            return GestureDetector(
                              onTap: () {
                                if (word.isNotEmpty) {
                                  setState(() {
                                    _usedWords.remove(word);
                                    selectedWords.removeAt(index);
                                  });
                                }
                              },
                              child: Container(
                                width: 100,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      word.isNotEmpty
                                          ? Color.fromARGB(255, 75, 224, 209)
                                          : Colors.white,
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  word,
                                  style: const TextStyle(color: Colors.black),
                                ),
                              ),
                            );
                          },
                          onAcceptWithDetails: (details) {
                            if (selectedWords.length < originalOrder.length) {
                              setState(() {
                                selectedWords.add(details.data);
                                _usedWords.add(details.data);
                              });
                            }
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (feedback.isNotEmpty)
                Column(
                  children: [
                    AnimatedBuilder(
                      animation: _iconController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 + (_iconController.value * 0.5),
                          child: Icon(
                            isCorrect ? Icons.star : Icons.cancel,
                            color: isCorrect ? Colors.yellow : Colors.red,
                            size: 48,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      feedback,
                      style: TextStyle(
                        fontSize: 18,
                        color: isCorrect ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  foregroundColor: Colors.black,
                ),
                onPressed: _hasSubmitted ? loadNewTask : checkAnswer,
                child: Text(_hasSubmitted ? 'Next' : 'Submit'),
              ),
              const SizedBox(height: 20),
              Text('Score: $score | Streak: $streak'),
            ],
          ),
        ),
      ),
    );
  }
}
