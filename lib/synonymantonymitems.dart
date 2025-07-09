import 'package:flutter/material.dart';
import 'dart:math';
import 'core/local/user_session.dart';
import 'data/model/cefr_data.dart';

class SynAntMatchPage extends StatefulWidget {
  const SynAntMatchPage({super.key});

  @override
  State<SynAntMatchPage> createState() => _SynAntMatchPageState();
}

class _SynAntMatchPageState extends State<SynAntMatchPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;

  List<SynAntQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctInARow = 0;
  int _score = 0;
  bool _showIntro = true;
  bool _showLevelUp = false;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  String _feedback = '';
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadQuestionsForLevel(_currentLevel);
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

  void _loadQuestionsForLevel(String level) {
    final pool =
        synAntQuestions.where((q) => q.level == level).toList()..shuffle();

    setState(() {
      _questions = pool.take(10).toList();
      _currentIndex = 0;
      _score = 0;
      _correctInARow = 0;
      _showIntro = true;
      _showLevelUp = false;
      _hasAnswered = false;
      _feedback = '';
    });
  }

  void _checkAnswer(String selected, String correct) {
    setState(() {
      _hasAnswered = true;
      if (selected == correct) {
        _correctInARow++;
        _score++;
        _wasCorrect = true;
        _feedback = 'Great job!';
        _iconController.forward(from: 0);
        if (_correctInARow >= 10) _showLevelUp = true;
      } else {
        _correctInARow = 0;
        _wasCorrect = false;
        _feedback = 'Try again!';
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
        _loadQuestionsForLevel(_currentLevel);
      }
    });
  }

  void _retryQuestion() {
    setState(() {
      _hasAnswered = false;
      _feedback = '';
      _wasCorrect = false;
    });
  }

  void _levelUp() {
    final idx = cefrLevels.indexOf(_currentLevel);
    if (idx < cefrLevels.length - 1) {
      setState(() {
        _currentLevel = cefrLevels[idx + 1];
        UserSession.cefrLevel = _currentLevel;
        _showLevelUp = false;
      });
      _loadQuestionsForLevel(_currentLevel);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showIntro) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Synonym & Antonym Match'),
          backgroundColor: const Color(0xFF8ACBCC),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Match the word to the correct synonym or antonym.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Remember: synonym means similar meaning while antonyms means opposite meaning.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() => _showIntro = false),
                child: const Text("Start Game"),
              ),
            ],
          ),
        ),
      );
    }

    if (_showLevelUp) {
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
                "You've advanced to level $_currentLevel!",
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _levelUp,
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final shuffledOptions = [...question.options];
    if (!shuffledOptions.contains(question.answer)) {
      shuffledOptions[Random().nextInt(shuffledOptions.length)] =
          question.answer;
    }
    shuffledOptions.shuffle();

    return Scaffold(
      appBar: AppBar(
        title: Text('Synonym & Antonym Match ($_currentLevel)'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pick the ${question.type}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Word: ${question.word}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (!_hasAnswered)
                ...shuffledOptions.map(
                  (opt) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ElevatedButton(
                      onPressed: () => _checkAnswer(opt, question.answer),
                      child: Text(opt),
                    ),
                  ),
                ),
              if (_hasAnswered) ...[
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
                    fontSize: 18,
                    color: _wasCorrect ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_wasCorrect)
                      ElevatedButton(
                        onPressed: _retryQuestion,
                        child: const Text('Retry'),
                      ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Score: $_score/5 | Streak: $_correctInARow',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
