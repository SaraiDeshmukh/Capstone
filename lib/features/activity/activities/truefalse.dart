import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
class TrueFalsePage extends StatefulWidget {
  const TrueFalsePage({super.key});

  @override
  State<TrueFalsePage> createState() => _TrueFalsePageState();
}

class _TrueFalsePageState extends State<TrueFalsePage>
    with SingleTickerProviderStateMixin {
  late List<TrueFalseItem> questions;
  int currentIndex = 0;
  int _score = 0;
  int _correctInARow = 0;
  String level = UserSession.cefrLevel;
  String feedback = '';
  bool showStatement = false;
  bool showIntro = true;
  bool hasAnswered = false;
  bool showLevelUpScreen = false;
  bool wasCorrect = false;
  bool showConfetti = false;
  bool heardSentence = false;
  bool hasHeardSentence = false;
  int totalAttempts = 0; // NEW: to count total questions attempted


  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  late AnimationController _iconController;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _loadQuestions() {
    final all = trueFalseItems.where((q) => q.level == level).toList();
    all.shuffle();
    questions = all.take(10).toList();
    currentIndex = 0;
    _score = 0;
    _correctInARow = 0;
    feedback = '';
    showStatement = false;
    hasAnswered = false;
    heardSentence = false;
  }

  void _handleAnswer(bool userAnswer) {
    final correct = questions[currentIndex].isTrue == userAnswer;
      totalAttempts++; // ✅ Add this
    setState(() {
      hasAnswered = true;
      wasCorrect = correct;
      feedback = correct ? 'Correct!' : 'Oops! Try again.';
      _iconController.forward(from: 0);
      if (correct) {
        _score++;
        _correctInARow++;
        if (_correctInARow == 10) {
          showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              showConfetti = false;
              showLevelUpScreen = true;
            });
          });
        }
      } else {
        _correctInARow = 0;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (currentIndex < questions.length - 1) {
        currentIndex++;
        feedback = '';
        showStatement = false;
        hasAnswered = false;
        heardSentence = false;
      } else {
        _loadQuestions();
      }
    });
  }

void _levelUp() {
  final idx = levels.indexOf(level);
  if (idx < levels.length - 1) {
    final nextLevel = levels[idx + 1];

    setState(() async {
      // ✅ Log progress BEFORE changing level
      await logActivityProgress(
        activity: 'True or False',
        category: 'Comprehension',
        wpm: 0, // Not applicable
        correct: _score,
        total: totalAttempts,
        level: level,
      );

final result = ActivityResult(
      activityName: 'True or False',
      category: SkillCategory.Comprehension,
      pointsScored: _score,
      totalPoints: totalAttempts,
    );
    await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
      // 🔄 Then change CEFR level
      level = nextLevel;
      await UserSession.setCefrLevel(nextLevel);
      UserSession.cefrLevel = nextLevel;

      // 🔄 Reset state
      totalAttempts = 0;
      _loadQuestions();
      showLevelUpScreen = true;
    });
  }
}


  Future<void> _speak(String text) async {
    await flutterTts.setLanguage("en-IN");
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.1);
    await flutterTts.speak(text);
  }

  void _speakSentence(String text) async {
    setState(() {
      hasHeardSentence = true;
    });
    FlutterTts tts = FlutterTts();
    await tts.setLanguage("en-IN"); // Optional: use Indian English
    await tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    if (showConfetti) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        body: Center(
          child: Lottie.asset('assets/confetti.json', repeat: false),
        ),
      );
    }

    if (showLevelUpScreen) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            '🎉 Level Up!',
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),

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
                const Text(
                  "Awesome work!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "You've advanced to level $level!",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _levelUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text("Continue"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = questions[currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'True or False ($level)',
          style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child:
            showIntro
                ? Center(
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
                          "Read the sentence, then decide if the statement is true or false!",
                          style: TextStyle(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => setState(() => showIntro = false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text("Start Activity"),
                        ),
                      ],
                    ),
                  ),
                )
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 300,
                          maxWidth: 500,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB5E8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "Read the sentence, then decide if the statement is true or false.'.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 10),
                                ),
                                const SizedBox(height: 16),
                                if (!showStatement) ...[
                                  Text(
                                    current.sentence,
                                    style: const TextStyle(fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed:
                                        () => _speakSentence(current.sentence),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.yellow,
                                      foregroundColor: Colors.black,
                                    ),
                                    child: const Text("🔊 Hear Sentence"),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed:
                                        hasHeardSentence
                                            ? () => setState(
                                              () => showStatement = true,
                                            )
                                            : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.yellow,
                                      foregroundColor: Colors.black,
                                    ),
                                    child: const Text("Show Statement"),
                                  ),
                                ] else ...[
                                  Text(
                                    '"${current.statement}"',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  if (!hasAnswered)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () => _handleAnswer(true),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.yellow,
                                            foregroundColor: Colors.black,
                                          ),
                                          child: const Text("True"),
                                        ),
                                        const SizedBox(width: 20),
                                        ElevatedButton(
                                          onPressed: () => _handleAnswer(false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.yellow,
                                            foregroundColor: Colors.black,
                                          ),
                                          child: const Text("False"),
                                        ),
                                      ],
                                    ),
                                  const SizedBox(height: 20),
                                  if (feedback.isNotEmpty)
                                    Column(
                                      children: [
                                        AnimatedBuilder(
                                          animation: _iconController,
                                          builder: (context, child) {
                                            return Transform.scale(
                                              scale:
                                                  1.0 +
                                                  (_iconController.value * 0.5),
                                              child: Icon(
                                                wasCorrect
                                                    ? Icons.star
                                                    : Icons.cancel,
                                                color:
                                                    wasCorrect
                                                        ? Colors.yellow
                                                        : Colors.red,
                                                size: 48,
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          feedback,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color:
                                                feedback.startsWith('Correct')
                                                    ? Colors.green
                                                    : Colors.red,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        ElevatedButton(
                                          onPressed: _nextQuestion,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.yellow,
                                            foregroundColor: Colors.black,
                                          ),
                                          child: Text(
                                            currentIndex < questions.length - 1
                                                ? 'Next'
                                                : 'Restart',
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Score: $_score   |   Streak: $_correctInARow",
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}
