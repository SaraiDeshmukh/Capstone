import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';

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
  bool _showIntro = true;
  String _feedback = '';
  bool _hasAnswered = false;
  bool _showLevelUpScreen = false;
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
      _showIntro = true;
      _showLevelUpScreen = false;
    });
  }

  void _speak(String text) async {
    await _tts.stop();
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  void _checkAnswer(String selected) {
    final correct = _questions[_index].correct;
    setState(() {
      _hasAnswered = true;
      _wasCorrect = selected == correct;
      if (_wasCorrect) {
        _correctInARow++;
        _score++;
        _feedback = 'Great job!';
      } else {
        _correctInARow = 0;
        _feedback = 'Oops! That wasn’t quite right.';
      }
      _iconController.forward(from: 0);
      if (_correctInARow >= 10) _levelUp();
    });
  }

  void _next() {
    setState(() {
      if (_index < _questions.length - 1) {
        _index++;
        _feedback = '';
        _hasAnswered = false;
      } else {
        _loadLevel(); // restart
      }
    });
  }

  void _levelUp() {
    final i = cefrLevels.indexOf(_currentLevel);
    if (i < cefrLevels.length - 1) {
      _currentLevel = cefrLevels[i + 1];
      UserSession.cefrLevel = _currentLevel;
      _showLevelUpScreen = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showLevelUpScreen) {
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
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  _loadLevel();
                },
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final question = _questions[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text("What Happens Next? ($_currentLevel)"),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            _showIntro
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                        child: const Text("Start"),
                      ),
                    ],
                  ),
                )
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      const Text(
                        "What happens next?",
                        textAlign: TextAlign.center,
                      ),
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
                                color: _wasCorrect ? Colors.green : Colors.red,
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
