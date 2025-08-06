import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'dart:math';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';


class SpellingGamePage extends StatefulWidget {
  final String initialLevel;
  const SpellingGamePage({super.key, required this.initialLevel});

  @override
  State<SpellingGamePage> createState() => _SpellingGamePageState();
}

class _SpellingGamePageState extends State<SpellingGamePage>
    with SingleTickerProviderStateMixin {
  final Map<String, List<SpellingTask>> levelTasks = {};
  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  int correctStreak = 0;
  int totalCorrect = 0;
  int totalAttempts = 0;
  late SpellingTask currentTask;
  String userInput = '';
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  bool showConfetti = false;
  bool showLevelUpScreen = false;

  final rand = Random();
  late AnimationController _starController;

  final TextEditingController _textController = TextEditingController();
  bool inputEnabled = true;

  @override
  void initState() {
    super.initState();
    currentLevel = widget.initialLevel;
    for (final level in levels) {
      levelTasks[level] =
          spellingTasks.where((t) => t.level == level).toList()..shuffle();
    }
    _loadNextTask();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _loadNextTask() {
    final tasks = levelTasks[currentLevel]!;
    currentTask = tasks[rand.nextInt(tasks.length)];
    userInput = '';
    showFeedback = false;
    _textController.clear();
    inputEnabled = true;
  }

void _submitAnswer() async {
  final isCorrect =
      userInput.trim().toLowerCase() == currentTask.answer.toLowerCase();

  totalAttempts++; // ✅ Count every submission

  setState(() {
    showFeedback = true;
    correct = isCorrect;
    _textController.clear();
    inputEnabled = false;
  });

  if (isCorrect) {
    correctStreak++;
    totalCorrect++;
    _starController.forward(from: 0);

    if (correctStreak >= 10) {
      // ✅ Log progress before level up
      await logActivityProgress(
        activity: 'Fill in the Blanks',
        category: 'Spelling',
        wpm: 0, // Not needed here
        correct: totalCorrect,
        total: totalAttempts,
        level: currentLevel,
      );
final result = ActivityResult(
  activityName: 'Fill in the Blanks',
  category: SkillCategory.Spelling, 
   pointsScored: totalCorrect,   
  totalPoints: totalAttempts,          
);
await UserProgressManager().addResult(result);

if (UserProgressManager().canLevelUpCEFR()) {
  final nextLevel = UserSession.getNextCefrLevel();
  await UserSession.setCefrLevel(nextLevel);
}

//NEW✨✨

      final nextIndex = levels.indexOf(currentLevel) + 1;
      if (nextIndex < levels.length) {
        setState(() {
          showConfetti = true;
        });

        Future.delayed(const Duration(seconds: 3), () {
          setState(() {
            showConfetti = false;
            showLevelUpScreen = true;
            currentLevel = levels[nextIndex];

            // ✅ Save new level to session
            UserSession.cefrLevel = currentLevel;
            UserSession.setCefrLevel(currentLevel);

            // ✅ Reset
            correctStreak = 0;
            totalCorrect = 0;
            totalAttempts = 0;
          });
        });
      }
    }
  } else {
    correctStreak = 0;
  }
}

  void _continueAfterLevelUp() {
    setState(() {
      showLevelUpScreen = false;
      _loadNextTask();
    });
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

    if (showLevelUpScreen) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text('Level Up!', style: GoogleFonts.leagueSpartan()),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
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
                  onPressed: _continueAfterLevelUp,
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
          title: Text('Fill in the blanks', style: GoogleFonts.leagueSpartan()),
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
                const Text(
                  'Listen, think, and type the correct spelling!\nGet 10 correct in a row to level up!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text('Start'),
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
          'Fill in the blanks (Level $currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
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
                      currentTask.prompt,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 20),
                    _buildBlankBoxes(currentTask.answer),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _textController,
                      enabled: inputEnabled,
                      onChanged: (val) => setState(() => userInput = val),
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: 'Type your answer',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (!showFeedback)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _submitAnswer,
                  child: const Text('Check Answer'),
                ),
              if (showFeedback) ...[
                AnimatedBuilder(
                  animation: _starController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_starController.value * 0.5),
                      child: Icon(
                        correct ? Icons.star : Icons.cancel,
                        color: correct ? Colors.yellow : Colors.red,
                        size: 48,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  correct ? 'Great job!' : 'Oops! Try the next one.',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!correct)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            showFeedback = false;
                            userInput = '';
                            inputEnabled = true;
                          });
                        },
                        child: const Text('Retry'),
                      ),
                    if (!correct) const SizedBox(width: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _loadNextTask();
                          inputEnabled = true;
                          showFeedback = false;
                        });
                      },
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Streak: $correctStreak   |   Score: $totalCorrect',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlankBoxes(String answer) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(answer.length, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 30,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            color: index < userInput.length ? Colors.white : Colors.grey[300],
          ),
          alignment: Alignment.center,
          child: Text(
            index < userInput.length ? userInput[index].toUpperCase() : '',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        );
      }),
    );
  }
}
