import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
class WhatHappensNextPage extends StatefulWidget {
  const WhatHappensNextPage({super.key});

  @override
  State<WhatHappensNextPage> createState() => _WhatHappensNextPageState();
}

class _WhatHappensNextPageState extends State<WhatHappensNextPage>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  String _currentLevel = UserSession.cefrLevel;
  List<WhatHappensNextQuestion> _questions = [];
  int _index = 0;
  int _correctInARow = 0;
  int _score = 0;
  int _totalAttempts = 0; // NEW
  bool _showIntro = true;
  String _feedback = '';
  bool _hasAnswered = false;
  bool _showLevelUpScreen = false;
  bool _showConfetti = false;
  bool _wasCorrect = false;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadLevel();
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

  void _loadLevel() {
    final levelQuestions =
        whatHappensNextQuestions.where((q) => q.level == _currentLevel).toList()
          ..shuffle();
    setState(() {
      _questions = levelQuestions.take(10).toList();
      _index = 0;
      _score = 0;
      _correctInARow = 0;
      _feedback = '';
      _hasAnswered = false;
      _showLevelUpScreen = false;
    });
  }

  void _speak(String text) async {
    await _tts.setLanguage("en-IN");
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  void _checkAnswer(String selected) {
  final correct = _questions[_index].correct;

  _totalAttempts++; // NEW: count every question attempt

  setState(() {
    _hasAnswered = true;
    _wasCorrect = selected == correct;

    if (_wasCorrect) {
      _correctInARow++;
      _score++;
      _feedback = 'Great job!';

      if (_correctInARow >= 10) {
        _showConfetti = true;
        Future.delayed(const Duration(seconds: 3), () {
          setState(() {
            _showConfetti = false;
            _showLevelUpScreen = true;
          });
        });
      }
    } else {
      _correctInARow = 0;
      _feedback = 'Oops! That wasn’t quite right.';
    }

    _iconController.forward(from: 0);
  });
}


  void _next() {
    setState(() {
      _feedback = '';
      _hasAnswered = false;
      _index = (_index + 1) % _questions.length; // Loop indefinitely
    });
  }

Future<void> _levelUp() async {
  // Log progress BEFORE changing the level
  await logActivityProgress(
    activity: 'What Happens Next?',
    category: 'Comprehension',
    wpm: 0, // WPM not applicable
    correct: _score,
    total: _totalAttempts,
    level: _currentLevel,
  );

final result = ActivityResult(
      activityName: 'What Happens Next?',
      category: SkillCategory.Comprehension,
      pointsScored: _score,
      totalPoints: _totalAttempts,
    );
    UserProgressManager().addResult(result);

   
    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
  // Now advance the CEFR level
  final i = cefrLevels.indexOf(_currentLevel);
  if (i < cefrLevels.length - 1) {
    _currentLevel = cefrLevels[i + 1];
    await UserSession.setCefrLevel(_currentLevel);
    UserSession.cefrLevel = _currentLevel;
  }

  // Reset state
  _score = 0;
  _correctInARow = 0;
  _totalAttempts = 0;
  _loadLevel();
}

  Widget _buildPinkCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD6E8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];

    if (_showConfetti) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
          title: const Text('🎉 You did it!'),
        ),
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

    if (_showLevelUpScreen) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
          title: Text(
            'Level Up!',
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),
        ),
        body: Center(
          child: _buildPinkCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "🎉 Awesome work!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "You've advanced to level $_currentLevel!",
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _levelUp,
                  child: const Text("Continue"),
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
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
        title: Text(
          "What Happens Next? ($_currentLevel)",
          style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            _showIntro
                ? Center(
                  child: _buildPinkCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Listen to the story snippet and guess what happens next!",
                          style: TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() => _showIntro = false);
                            _speak(question.snippet);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow,
                          ),
                          child: const Text("Start"),
                        ),
                      ],
                    ),
                  ),
                )
                : Center(
                  child: _buildPinkCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Story:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(question.snippet, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _speak(question.snippet),
                          icon: const Icon(Icons.volume_up),
                          label: const Text("Listen Again"),
                        ),
                        const SizedBox(height: 16),
                        const Text("What happens next?"),
                        const SizedBox(height: 8),
                        ...question.options.map(
                          (opt) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: ElevatedButton(
                              onPressed:
                                  _hasAnswered ? null : () => _checkAnswer(opt),
                              child: Text(opt),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_feedback.isNotEmpty)
                          Column(
                            children: [
                              AnimatedBuilder(
                                animation: _iconController,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: 1.0 + (_iconController.value * 0.5),
                                    child: Icon(
                                      _wasCorrect ? Icons.star : Icons.cancel,
                                      color:
                                          _wasCorrect
                                              ? Colors.yellow
                                              : Colors.red,
                                      size: 48,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _feedback,
                                style: TextStyle(
                                  fontSize: 16,
                                  color:
                                      _wasCorrect ? Colors.green : Colors.red,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        if (_hasAnswered)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: ElevatedButton(
                              onPressed: _next,
                              child: Text(
                                _index < _questions.length - 1
                                    ? "Next"
                                    : "Restart",
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        Text(
                          "Score: $_score  |   Streak: $_correctInARow",
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}
