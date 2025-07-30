import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class VerbHeroPage extends StatefulWidget {
  const VerbHeroPage({super.key});

  @override
  State<VerbHeroPage> createState() => _VerbHeroPageState();
}

class _VerbHeroPageState extends State<VerbHeroPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;

  List<VerbHeroItem> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _correctInARow = 0;
  int _totalAttempts = 0; // NEW
  bool _showInstructions = true;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  bool _showLevelUp = false;
  String _feedback = '';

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
    final pool =
        verbHeroQuestions.where((q) => q.level == _currentLevel).toList()
          ..shuffle();
    _questions = pool.take(10).toList();
    _currentIndex = 0;
    _score = 0;
    _correctInARow = 0;
    _hasAnswered = false;
    _feedback = '';
  }

  void _checkAnswer(String selected, String correct) {
    final isCorrect = selected == correct;
    _totalAttempts++; // NEW
    setState(() {
      _hasAnswered = true;
      _wasCorrect = isCorrect;
      

      if (isCorrect) {
        _correctInARow++;
        _score++;
        _feedback = 'Great job!';
        _iconController.forward(from: 0);

        if (_correctInARow >= 10) {
          _showLevelUp = true;
        }
      } else {
        _correctInARow = 0;
        _feedback = 'Oops! Try again.';
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _hasAnswered = false;
      _feedback = '';
      _wasCorrect = false;
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        _loadQuestions();
      }
    });
  }

  void _retry() {
    setState(() {
      _hasAnswered = false;
      _wasCorrect = false;
      _feedback = '';
    });
  }

 void _levelUp() async {
  final idx = cefrLevels.indexOf(_currentLevel);
  if (idx < cefrLevels.length - 1) {
    // ✅ Step 1: Log this attempt
    await logActivityProgress(
      activity: 'Verb Hero',
      category: 'Grammar',
      wpm: 0,
      correct: _score,
      total: _totalAttempts,
      level: _currentLevel,
    );

    // ✅ Step 2: Add to UserProgressManager
    final result = ActivityResult(
      activityName: 'Verb Hero',
      category: SkillCategory.Grammar,
      pointsScored: _score,
      totalPoints: _totalAttempts,
    );
    UserProgressManager().addResult(result);

    // ✅ Step 3: Check for CEFR level-up
    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }

    // ✅ Step 4: Continue with visual level-up
    setState(() {
      _currentLevel = cefrLevels[idx + 1];
      UserSession.cefrLevel = _currentLevel;
      _showLevelUp = false;
      _score = 0;
      _correctInARow = 0;
      _totalAttempts = 0;
      _loadQuestions();
    });
  }
} // changed whole void level up ✨✨

  @override
  Widget build(BuildContext context) {
    if (_showLevelUp) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            '🎉 Level Up! ($_currentLevel)',
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Awesome work!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  "You've advanced to level $_currentLevel!",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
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

    if (_showInstructions) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            "Verb Hero ($_currentLevel)",
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Welcome to Verb Hero!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Read the sentence carefully. Choose the correct verb form to complete it.\n\nGet 10 right in a row to level up!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => setState(() => _showInstructions = false),
                  child: const Text('Start Playing'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final options = [...question.options]..shuffle();

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Verb Hero ($_currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  question.sentence.replaceAll('___', '____'),
                  style: const TextStyle(fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (!_hasAnswered)
                  ...options.map(
                    (opt) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ElevatedButton(
                        onPressed: () => _checkAnswer(opt, question.answer),
                        child: Text(opt),
                      ),
                    ),
                  ),
                if (_hasAnswered)
                  Column(
                    children: [
                      AnimatedBuilder(
                        animation: _iconController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + (_iconController.value * 0.5),
                            child: Icon(
                              _wasCorrect ? Icons.star : Icons.cancel,
                              color: _wasCorrect ? Colors.yellow : Colors.red,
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
                          color: _wasCorrect ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!_wasCorrect)
                            ElevatedButton(
                              onPressed: _retry,
                              child: const Text("Try Again"),
                            ),
                          if (!_wasCorrect) const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: _nextQuestion,
                            child: const Text("Next"),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 30),
                Text(
                  'Score: $_score |  Streak: $_correctInARow',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
