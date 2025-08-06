import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../../core/local/progresslogger.dart'; 
import '../../../core/local/progressmanager.dart';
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
  int totalAttempts = 0; // NEW
  int _correctInARow = 0;
  bool _showIntro = true;
  bool _showLevelUp = false;
  bool _hasSubmitted = false;
  bool _wasCorrect = false;
  String _feedback = '';
  int? _selectedWordIndex;
  String _editedWord = '';
  List<String> _userWords = [];
  bool _showConfetti = false;
  final TextEditingController _editController = TextEditingController();

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadQuestionsForLevel(_currentLevel);
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _editController.addListener(() {
      setState(() {
        _editedWord = _editController.text;
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _editController.dispose();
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
      _userWords = _questions.first.incorrect.split(' ');
    });
  }

  void _checkAnswer() {
    totalAttempts++; // ✅ Count every submission
    if (_selectedWordIndex != null) {
      _userWords.removeAt(_selectedWordIndex!);
      List<String> editedWords = _editedWord.trim().split(' ');
      editedWords = editedWords.where((word) => word.isNotEmpty).toList();
      _userWords.insertAll(_selectedWordIndex!, editedWords);
    }

    final correctWords = _questions[_currentIndex].correct.split(' ');
    final isCorrect = const ListEquality().equals(_userWords, correctWords);

    setState(() {
      _hasSubmitted = true;
      _wasCorrect = isCorrect;
      _feedback = isCorrect ? 'Great job!' : 'Try again!';
      _iconController.forward(from: 0);

      if (isCorrect) {
        _correctInARow++;
        _score++;
        if (_correctInARow >= 10) {
          _showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              _showConfetti = false;
              _showLevelUp = true;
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
      _hasSubmitted = false;
      _feedback = '';
      _selectedWordIndex = null;
      _editedWord = '';
      _wasCorrect = false;
      _editController.clear(); // Clear the text controller
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _userWords = _questions[_currentIndex].incorrect.split(' ');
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
      _editController.clear(); // Clear the text controller
      // Reset to original incorrect sentence
      _userWords = _questions[_currentIndex].incorrect.split(' ');
    });
  }

void _levelUp() {
  final idx = cefrLevels.indexOf(_currentLevel);
  if (idx < cefrLevels.length - 1) {
    final nextLevel = cefrLevels[idx + 1];

    setState(() async {
      // ✅ Log before level changes
      await logActivityProgress(
        activity: 'Fix the Sentence',
        category: 'Grammar',
        wpm: 0,
        correct: _score,
        total: totalAttempts,
        level: _currentLevel,
      );
final result = ActivityResult(
      activityName: 'Fix the Sentence',
      category: SkillCategory.Grammar,
      pointsScored:  _score,
      totalPoints: totalAttempts,
    );
  await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
      _currentLevel = nextLevel;
      await UserSession.setCefrLevel(nextLevel);
      UserSession.cefrLevel = nextLevel;

      totalAttempts = 0; // Reset for new level
      _showLevelUp = false;
      _loadQuestionsForLevel(_currentLevel);
    });
  }
}


  String _getNextLevel() {
    final idx = cefrLevels.indexOf(_currentLevel);
    return idx < cefrLevels.length - 1 ? cefrLevels[idx + 1] : _currentLevel;
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];

    if (_showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text('Fix the Sentence', style: GoogleFonts.leagueSpartan()),
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB5E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tap the incorrect word to fix it. Type the correction, then submit!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => setState(() => _showIntro = false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_showConfetti) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        body: Center(
          child: Lottie.asset('assets/confetti.json', repeat: false),
        ),
      );
    }

    if (_showLevelUp) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text('🎉 Level Up!', style: GoogleFonts.leagueSpartan()),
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
                  "You've advanced to level ${_getNextLevel()}!",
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

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Fix the Sentence ($_currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // FIXED: Center-aligned container
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB5E8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Tap a word to edit it. Fix the sentence!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: List.generate(_userWords.length, (index) {
                        return GestureDetector(
                          onTap:
                              _hasSubmitted
                                  ? null
                                  : () {
                                    // First, apply any pending changes from the previous selection
                                    if (_selectedWordIndex != null &&
                                        _selectedWordIndex != index) {
                                      _userWords.removeAt(_selectedWordIndex!);
                                      List<String> editedWords = _editedWord
                                          .trim()
                                          .split(' ');
                                      editedWords =
                                          editedWords
                                              .where((word) => word.isNotEmpty)
                                              .toList();
                                      _userWords.insertAll(
                                        _selectedWordIndex!,
                                        editedWords,
                                      );
                                    }

                                    setState(() {
                                      _selectedWordIndex = index;
                                      _editedWord = _userWords[index];
                                      _editController.text = _userWords[index];
                                    });
                                  },
                          child: Chip(
                            label: Text(
                              index == _selectedWordIndex
                                  ? _editedWord
                                  : _userWords[index],
                              style: const TextStyle(fontSize: 18),
                            ),
                            backgroundColor:
                                index == _selectedWordIndex
                                    ? Colors.tealAccent
                                    : Colors.grey[200],
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    // FIXED: Center-aligned text field
                    if (_selectedWordIndex != null && !_hasSubmitted)
                      Center(
                        child: Container(
                          width: 200, // Fixed width for better center alignment
                          child: TextField(
                            controller: _editController,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              labelText: 'Edit selected word',
                              // FIXED: Center-aligned label
                              alignLabelWithHint: true,
                            ),
                          ),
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
                                  color:
                                      _wasCorrect ? Colors.yellow : Colors.red,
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (!_hasSubmitted)
              ElevatedButton(
                onPressed: _checkAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Submit'),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_wasCorrect)
                    ElevatedButton(
                      onPressed: _retry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Retry'),
                    ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Next'),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            Text(
              'Score: $_score | Streak: $_correctInARow',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
