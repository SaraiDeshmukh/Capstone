import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class StorySnippetsPage extends StatefulWidget {
  const StorySnippetsPage({super.key});

  @override
  State<StorySnippetsPage> createState() => _StorySnippetsPageState();
}
DateTime? _startTime;
DateTime? _endTime;
int totalAttempts = 0; // NEW: to count total questions attempted



class _StorySnippetsPageState extends State<StorySnippetsPage>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  String _spokenAnswer = '';
  int score = 0;
  int correctStreak = 0;
  int levelIndex = 0;
  bool _showIntro = true;
  bool _showQuestion = false;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  bool _showConfetti = false;
  bool _showLevelUp = false;
  String _feedback = '';

  final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<CEFRActivity> currentStories = [];
  int _currentIndex = 0;

  late AnimationController _iconController;


  final Map<String, List<CEFRActivity>> storiesByLevel = {
    for (var level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'])
      level: cefrActivities.where((a) => a.level == level).toList(),
  };

  int _calculateWPM() {
  if (_startTime == null || _endTime == null || _spokenAnswer.trim().isEmpty) return 0;
  final durationInMinutes = _endTime!.difference(_startTime!).inSeconds / 60.0;
  final wordCount = _spokenAnswer.trim().split(RegExp(r'\s+')).length;
  return durationInMinutes > 0 ? (wordCount / durationInMinutes).round() : 0;
}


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

  void _speak(String text) async {
    await _tts.setLanguage("en-IN");
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  void _startListening() async {
    _spokenAnswer = '';
    bool available = await _speech.initialize(
      onStatus:
          (status) => setState(() => _isListening = status == 'listening'),
      onError: (error) => print('Error: $error'),
    );
    if (available) {
      _startTime = DateTime.now();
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
  _endTime = DateTime.now(); // NEW: set end time before evaluation
  _evaluate();
  }

  void _evaluate() {
  final originalWords = currentStories[_currentIndex]
      .expectedKeywords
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

  totalAttempts++; // NEW: Count every answered question

  setState(() {
    _wasCorrect = matchCount > 0;
    _hasAnswered = true;

    if (_wasCorrect) {
      score++;
      correctStreak++;
      _feedback = 'Great job! You answered correctly!';
      _iconController.forward(from: 0);

      if (correctStreak >= 10 && levelIndex < levels.length - 1) {
        _showConfetti = true;
        Future.delayed(const Duration(seconds: 3), () {
          setState(() {
            _showConfetti = false;
            _showLevelUp = true;
          });
        });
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

  void _levelUp() {
  if (levelIndex < levels.length - 1) {
    final wpm = _calculateWPM(); // NEW: calculate WPM

    setState(() async {
      levelIndex++;
      UserSession.cefrLevel = levels[levelIndex];

      // Log progress to Firestore with actual data
      await logActivityProgress(
  activity: 'Story Snippets',
  category: 'Comprehension',
  wpm: wpm,
  correct: score,
  total: totalAttempts,
  level: levels[levelIndex],
);

final result = ActivityResult(
      activityName: 'Story Snippets',
      category: SkillCategory.Comprehension,
      pointsScored: score,
      totalPoints: totalAttempts,
    );
   await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
      await UserSession.setCefrLevel(levels[levelIndex]);

      // Reset for new level
      score = 0;
      correctStreak = 0;
      totalAttempts = 0;
      _showLevelUp = false;
      _loadStoriesForLevel();
    });
  }
}


  Widget _buildPinkCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: const Color(0xFFFFB5E8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final CEFRActivity current = currentStories[_currentIndex];
    final level = levels[levelIndex];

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

    if (_showLevelUp) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFC77DFF),
          foregroundColor: Colors.black,
          title: const Text('🎉 Level Up!'),
        ),
        body: Center(
          child: _buildPinkCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Fantastic!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "You've advanced to level ${levels[levelIndex]}!",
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
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
        title: Text(
          'Story Snippets (Level $level)',
          style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child:
            _showIntro
                ? Center(
                  child: _buildPinkCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Listen to the story and answer the question!\nSpeak clearly and in full sentences.",
                          style: TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow,
                          ),
                          onPressed: () => setState(() => _showIntro = false),
                          child: const Text("Start Activity"),
                        ),
                      ],
                    ),
                  ),
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_showQuestion)
                      Expanded(
                        child: Center(
                          child: _buildPinkCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  current.passage,
                                  style: const TextStyle(fontSize: 18),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () => _speak(current.passage),
                                  child: const Text("Hear the Sentence"),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.yellow,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _showQuestion = true;
                                      _spokenAnswer = '';
                                      _hasAnswered = false;
                                      _wasCorrect = false;
                                      _feedback = '';
                                    });
                                  },
                                  child: const Text("Show Question"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Center(
                          child: _buildPinkCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  current.question,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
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
                                Text(
                                  'You said: $_spokenAnswer',
                                  textAlign: TextAlign.center,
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
                                  'Score: $score  |  Streak: $correctStreak',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}
