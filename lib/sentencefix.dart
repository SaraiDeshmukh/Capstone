import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';

class FixTheSentencePage extends StatefulWidget {
  const FixTheSentencePage({super.key});

  @override
  State<FixTheSentencePage> createState() => _FixTheSentencePageState();
}

class _FixTheSentencePageState extends State<FixTheSentencePage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;
  List<FixSentenceItem> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _correctInARow = 0;
  bool _showIntro = true;
  bool _showLevelUp = false;
  bool _hasSubmitted = false;
  bool _wasCorrect = false;
  String _feedback = '';
  int? _selectedWordIndex;
  String _editedWord = '';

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
        fixSentenceQuestions.where((q) => q.level == level).toList()..shuffle();
    setState(() {
      _questions = pool.take(10).toList();
      _currentIndex = 0;
      _score = 0;
      _correctInARow = 0;
      _showIntro = true;
      _showLevelUp = false;
      _hasSubmitted = false;
      _feedback = '';
      _editedWord = '';
      _selectedWordIndex = null;
    });
  }

  void _checkAnswer() {
    final correctWords = _questions[_currentIndex].correct.split(' ');
    final userWords = List<String>.from(
      _questions[_currentIndex].incorrect.split(' '),
    );
    if (_selectedWordIndex != null && _editedWord.isNotEmpty) {
      userWords[_selectedWordIndex!] = _editedWord;
    }

    final isCorrect = const ListEquality().equals(userWords, correctWords);
    setState(() {
      _hasSubmitted = true;
      _wasCorrect = isCorrect;
      _feedback = isCorrect ? 'Great job!' : 'Try again!';
      _iconController.forward(from: 0);

      if (isCorrect) {
        _correctInARow++;
        _score++;
        if (_correctInARow >= 10) {
          _showLevelUp = true;
        }
      } else {
        _correctInARow = 0;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _hasSubmitted = false;
      _feedback = '';
      _selectedWordIndex = null;
      _editedWord = '';
      _wasCorrect = false;
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        _loadQuestionsForLevel(_currentLevel);
      }
    });
  }

  void _retry() {
    setState(() {
      _hasSubmitted = false;
      _feedback = '';
      _editedWord = '';
      _selectedWordIndex = null;
      _correctInARow = 0;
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
    final question = _questions[_currentIndex];
    final userWords = List<String>.from(question.incorrect.split(' '));

    if (_showIntro) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Fix the Sentence'),
          backgroundColor: const Color(0xFF8ACBCC),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Tap the incorrect word to fix it. Type the correction, then submit!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _showIntro = false),
                  child: const Text('Start'),
                ),
              ],
            ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Fix the Sentence ($_currentLevel)'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                spacing: 8,
                children: List.generate(userWords.length, (index) {
                  return GestureDetector(
                    onTap:
                        _hasSubmitted
                            ? null
                            : () => setState(() {
                              _selectedWordIndex = index;
                              _editedWord = userWords[index];
                            }),
                    child: Chip(
                      label: Text(
                        index == _selectedWordIndex
                            ? _editedWord
                            : userWords[index],
                        style: const TextStyle(fontSize: 18),
                      ),
                      backgroundColor:
                          index == _selectedWordIndex
                              ? Colors.amber
                              : Colors.grey[200],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              if (_selectedWordIndex != null && !_hasSubmitted)
                TextField(
                  onChanged: (val) => setState(() => _editedWord = val),
                  controller: TextEditingController(text: _editedWord),
                  decoration: const InputDecoration(
                    labelText: 'Edit selected word',
                  ),
                ),
              const SizedBox(height: 20),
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
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              if (!_hasSubmitted)
                ElevatedButton(
                  onPressed: _checkAnswer,
                  child: const Text('Submit'),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_wasCorrect)
                      ElevatedButton(
                        onPressed: _retry,
                        child: const Text('Retry'),
                      ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              Text('Score: $_score / 10', style: const TextStyle(fontSize: 16)),
              Text(
                'Streak: $_correctInARow',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
