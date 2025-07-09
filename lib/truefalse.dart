import 'package:flutter/material.dart';
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';

class TrueFalsePage extends StatefulWidget {
  const TrueFalsePage({super.key});

  @override
  State<TrueFalsePage> createState() => _TrueFalsePageState();
}

class _TrueFalsePageState extends State<TrueFalsePage>
    with SingleTickerProviderStateMixin {
  late List<TrueFalseItem> questions;
  int currentIndex = 0;
  int _score = 0; // Track score separately
  int _correctInARow = 0; // Track streak separately
  String level = UserSession.cefrLevel;
  String feedback = '';
  bool showStatement = false;
  bool showIntro = true;
  bool hasAnswered = false;
  bool showLevelUpScreen = false;
  bool wasCorrect = false;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  late AnimationController _iconController;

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
    _score = 0; // Reset score
    _correctInARow = 0; // Reset streak
    feedback = '';
    showStatement = false;
    hasAnswered = false;
  }

  void _handleAnswer(bool userAnswer) {
    final correct = questions[currentIndex].isTrue == userAnswer;
    setState(() {
      hasAnswered = true;
      wasCorrect = correct;
      if (correct) {
        _score++; // Increase score on correct answer
        _correctInARow++; // Increase streak on correct answer
        feedback = 'Correct!';
        _iconController.forward(from: 0);
        if (_correctInARow == 10) _levelUp();
      } else {
        _correctInARow = 0; // Reset streak on incorrect answer
        feedback = 'Oops! Try again.';
        _iconController.forward(from: 0);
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
      } else {
        _loadQuestions();
      }
    });
  }

  void _levelUp() {
    final idx = levels.indexOf(level);
    if (idx < levels.length - 1) {
      level = levels[idx + 1];
      UserSession.cefrLevel = level;
      _loadQuestions();
      showLevelUpScreen = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showLevelUpScreen) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('🎉 Level Up!'),
          backgroundColor: const Color(0xFF8ACBCC),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Awesome work!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                "You've advanced to level $level!",
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    showLevelUpScreen = false;
                    showIntro = true;
                  });
                },
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      );
    }

    final current = questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('True or False'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child:
            showIntro
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Read the sentence, then decide if the statement is true or false!",
                        style: TextStyle(fontSize: 20),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => setState(() => showIntro = false),
                        child: const Text("Start Activity"),
                      ),
                    ],
                  ),
                )
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Level: $level',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (!showStatement) ...[
                        Text(
                          current.sentence,
                          style: const TextStyle(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => setState(() => showStatement = true),
                          child: const Text("Show Question"),
                        ),
                      ],

                      if (showStatement) ...[
                        Text(
                          '"${current.statement}"',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        if (!hasAnswered)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () => _handleAnswer(true),
                                child: const Text('True'),
                              ),
                              const SizedBox(width: 20),
                              ElevatedButton(
                                onPressed: () => _handleAnswer(false),
                                child: const Text('False'),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        if (feedback.isNotEmpty)
                          Column(
                            children: [
                              AnimatedBuilder(
                                animation: _iconController,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: 1.0 + (_iconController.value * 0.5),
                                    child: Icon(
                                      wasCorrect ? Icons.star : Icons.cancel,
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
                            ],
                          ),
                        if (hasAnswered) const SizedBox(height: 16),
                        if (hasAnswered)
                          ElevatedButton(
                            onPressed: _nextQuestion,
                            child: Text(
                              currentIndex < questions.length - 1
                                  ? 'Next'
                                  : 'Restart',
                            ),
                          ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        "Score: $_score / 10   |   Streak: $_correctInARow",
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
