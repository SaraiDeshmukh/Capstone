import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'core/local/user_session.dart';
import 'data/model/cefr_data.dart';

class StorySnippetsPage extends StatefulWidget {
  const StorySnippetsPage({super.key});

  @override
  State<StorySnippetsPage> createState() => _StorySnippetsPageState();
}

class _StorySnippetsPageState extends State<StorySnippetsPage>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenAnswer = '';
  int score = 0;
  int correctStreak = 0;
  int levelIndex = 0;
  bool _showIntro = true;
  bool _showQuestion = false;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  String _feedback = '';

  final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<CEFRActivity> currentStories = [];
  int _currentIndex = 0;

  late AnimationController _iconController;

  final Map<String, List<CEFRActivity>> storiesByLevel = {
    for (var level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'])
      level: cefrActivities.where((a) => a.level == level).toList(),
  };

  @override
  void initState() {
    super.initState();
    levelIndex = levels.indexOf(UserSession.cefrLevel);
    _loadStoriesForLevel();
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

  void _loadStoriesForLevel() {
    final level = levels[levelIndex];
    currentStories = List.from(storiesByLevel[level]!);
    currentStories.shuffle();
    _currentIndex = 0;
    _showQuestion = false;
    _hasAnswered = false;
    _feedback = '';
    _spokenAnswer = '';
  }

  void _startListening() async {
    _spokenAnswer = '';
    bool available = await _speech.initialize(
      onStatus:
          (status) => setState(() => _isListening = status == 'listening'),
      onError: (error) => print('Error: $error'),
    );
    if (available) {
      _speech.listen(
        onResult: (val) {
          setState(() {
            _spokenAnswer = val.recognizedWords;
          });
        },
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
    _evaluate();
  }

  void _evaluate() {
    final originalWords =
        currentStories[_currentIndex].expectedKeywords
            .map((k) => k.toLowerCase())
            .toList();
    final spokenWords = _spokenAnswer
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(' ');

    int matchCount = 0;
    for (final word in originalWords) {
      if (spokenWords.contains(word)) matchCount++;
    }

    setState(() {
      _wasCorrect = matchCount > 0;
      _hasAnswered = true;

      if (_wasCorrect) {
        score++;
        correctStreak++;
        _feedback = 'Great job! You answered correctly!';
        _iconController.forward(from: 0);

        if (correctStreak >= 10 && levelIndex < levels.length - 1) {
          levelIndex++;
          correctStreak = 0;
          _loadStoriesForLevel();
        }
      } else {
        correctStreak = 0;
        _feedback = 'Oops! Try answering again in full sentences.';
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextStory() {
    setState(() {
      _showQuestion = false;
      _spokenAnswer = '';
      _feedback = '';
      _hasAnswered = false;
      _wasCorrect = false;

      if (_currentIndex < currentStories.length - 1) {
        _currentIndex++;
      } else {
        _loadStoriesForLevel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final CEFRActivity current = currentStories[_currentIndex];
    final level = levels[levelIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Story Snippets - Level $level'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child:
            _showIntro
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Listen to the story and answer the question!\nSpeak clearly and in full sentences.",
                        style: TextStyle(fontSize: 20),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => setState(() => _showIntro = false),
                        child: const Text("Start Activity"),
                      ),
                    ],
                  ),
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_showQuestion)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: Text(
                                  current.passage,
                                  style: const TextStyle(fontSize: 18),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed:
                                    () => setState(() => _showQuestion = true),
                                child: const Text("Show Question"),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: Text(
                                  current.question,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed:
                                    _isListening
                                        ? _stopListening
                                        : _startListening,
                                icon: Icon(
                                  _isListening ? Icons.stop : Icons.mic,
                                ),
                                label: Text(
                                  _isListening
                                      ? 'Stop Listening'
                                      : 'Speak Answer',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: Text(
                                  'You said: $_spokenAnswer',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_hasAnswered)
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
                                            _wasCorrect
                                                ? Icons.star
                                                : Icons.cancel,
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
                                            _wasCorrect
                                                ? Colors.green
                                                : Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 20),
                              if (_hasAnswered)
                                ElevatedButton(
                                  onPressed: _nextStory,
                                  child: const Text('Next'),
                                ),
                              const SizedBox(height: 16),
                              Text(
                                'Score: $score/10  |  Streak: $correctStreak',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}
