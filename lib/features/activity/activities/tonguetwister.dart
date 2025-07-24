import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/progresslogger.dart';

class TongueTwisterChallenge extends StatefulWidget {
  const TongueTwisterChallenge({super.key});

  @override
  State<TongueTwisterChallenge> createState() => _TongueTwisterChallengeState();
}

class _TongueTwisterChallengeState extends State<TongueTwisterChallenge>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  late AnimationController _iconController;
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  String _spokenText = '';
  double _accuracy = 0;
  double _wps = 0.0;
  DateTime? _startTime;
  bool _submitted = false;
  bool _passed = false;
  bool _showIntro = true;
  bool _showLevelUpScreen = false;

  int _correctInARow = 0;
  int _score = 0;
  int _currentIndex = 0;
  int _matchedWords = 0;
  int _totalWords = 0;
  int totalAttempts = 0; // NEW: to count total questions attempted
  String _currentLevel = UserSession.cefrLevel;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<TongueTwister> _twisters = [];

  @override
  void initState() {
    super.initState();
    _loadTwisters();
    _initSpeech();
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

  void _loadTwisters() {
    _twisters =
        tongueTwisters.where((t) => t.level == _currentLevel).toList()
          ..shuffle();
    _currentIndex = 0;
    _correctInARow = 0;
    _score = 0;
    _spokenText = '';
    _accuracy = 0;
    _wps = 0;
    _submitted = false;
    _passed = false;
     totalAttempts = 0; // ✅ Reset on new level
  }

  Future<void> _initSpeech() async {
    await _speech.initialize();
  }

  Future<void> _speak(String text) async {
    final rate = _ttsRateForLevel(_currentLevel);
    final pitch = _ttsPitchForLevel(_currentLevel);
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.speak(text);
  }

  Future<void> _startChallenge() async {
    final text = _twisters[_currentIndex].text;

    final available = await _speech.initialize();
    if (!available) return;

    _startTime = DateTime.now();
    _spokenText = '';
    _submitted = false;

    _speech.listen(
      onResult: (result) {
        setState(() {
          _spokenText = result.recognizedWords;
        });
      },
      listenFor: const Duration(seconds: 120),
      pauseFor: const Duration(seconds: 20),
      partialResults: true,
      localeId: 'en_IN',
    );

    setState(() => _isListening = true);
  }

  void _stopChallenge() {
    _speech.stop();
    _evaluate();
    setState(() => _isListening = false);
  }

  void _evaluate() {
    final target = _twisters[_currentIndex].text;
    final duration = DateTime.now().difference(_startTime ?? DateTime.now());
totalAttempts++; // ✅ Count every attempt

    List<String> spokenWords =
        _spokenText
            .toLowerCase()
            .replaceAll(RegExp(r'[^\w\s]'), '')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .toList();

    List<String> targetWords =
        target
            .toLowerCase()
            .replaceAll(RegExp(r'[^\w\s]'), '')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .toList();

    int matched = 0;
    for (int i = 0; i < targetWords.length && i < spokenWords.length; i++) {
      if (spokenWords[i] == targetWords[i]) matched++;
    }

    setState(() {
      _accuracy =
          targetWords.isEmpty ? 0 : (matched / targetWords.length) * 100;
      _wps = spokenWords.length / (duration.inMilliseconds / 1000);
      _submitted = true;
      _passed = matched >= targetWords.length * 0.8;
    });

    if (_passed) {
      _correctInARow++;
      _score++;
      if (_correctInARow >= 10) _levelUp();
    } else {
      _correctInARow = 0;
      _iconController.forward(from: 0);
    }
  }

  void _next() {
    setState(() {
      _spokenText = '';
      _accuracy = 0;
      _wps = 0;
      _submitted = false;
      _currentIndex = (_currentIndex + 1) % _twisters.length;
    });
  }

Future<void> _levelUp() async {
  int index = levels.indexOf(_currentLevel);
  if (index < levels.length - 1) {
    final nextLevel = levels[index + 1];

    // ✅ Log progress BEFORE changing the level
    await logActivityProgress(
      activity: 'Tongue Twister Challenge',
      category: 'Reading Fluency',
      correct: _score,
      total: totalAttempts,
      level: _currentLevel,
      wpm: 0,
    );

    // 🔄 Update CEFR level
    _currentLevel = nextLevel;
    await UserSession.setCefrLevel(nextLevel);

    // 🔁 Reset for new level
    setState(() {
      totalAttempts = 0;
      _score = 0;
      _correctInARow = 0;
      _showLevelUpScreen = true;
      _loadTwisters();
    });
  }
}


  double _ttsRateForLevel(String level) {
    switch (level) {
      case 'A1':
        return 0.45;
      case 'A2':
        return 0.5;
      case 'B1':
        return 0.55;
      case 'B2':
        return 0.6;
      case 'C1':
        return 0.65;
      case 'C2':
        return 0.7;
      default:
        return 0.5;
    }
  }

  double _ttsPitchForLevel(String level) {
    switch (level) {
      case 'A1':
        return 1.2;
      case 'A2':
        return 1.1;
      case 'B1':
        return 1.0;
      case 'B2':
        return 0.95;
      case 'C1':
        return 0.9;
      case 'C2':
        return 0.85;
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showLevelUpScreen) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('🌟 Level Up!'),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Container(
          color: const Color(0xFFA0E7E5),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB5E8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Amazing!",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "You've reached level $_currentLevel!",
                    style: const TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      _loadTwisters();
                      setState(() {
                        _showLevelUpScreen = false;
                        _showIntro = true;
                      });
                    },
                    child: const Text("Continue"),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final twister = _twisters[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tongue Twister Challenge ($_currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
      ),
      body: Container(
        color: const Color(0xFFA0E7E5),
        child: Center(
          child:
              _showIntro
                  ? Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB5E8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Listen and repeat each tongue twister clearly and quickly!',
                          style: TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () => setState(() => _showIntro = false),
                          child: const Text('Start Activity'),
                        ),
                      ],
                    ),
                  )
                  : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB5E8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      width: MediaQuery.of(context).size.width * 0.85,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            twister.text,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.yellow,
                                  foregroundColor: Colors.black,
                                ),
                                icon: const Icon(Icons.mic),
                                label: Text(_isListening ? 'Stop' : 'Start'),
                                onPressed:
                                    _isListening
                                        ? _stopChallenge
                                        : _startChallenge,
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.yellow,
                                  foregroundColor: Colors.black,
                                ),
                                icon: const Icon(Icons.volume_up),
                                label: const Text('Hear it'),
                                onPressed: () => _speak(twister.text),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (_spokenText.isNotEmpty || _submitted)
                            Column(
                              children: [
                                Text(
                                  '🔊 You said: $_spokenText',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                if (_submitted)
                                  Text(
                                    'Matched ${_accuracy.toStringAsFixed(0)}% of words!',
                                    textAlign: TextAlign.center,
                                  ),
                                Text(
                                  'Speed: ${_wps.toStringAsFixed(2)} words/sec',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          if (_submitted)
                            Column(
                              children: [
                                const SizedBox(height: 16),
                                Text(
                                  _passed
                                      ? 'Great job! Want to try the next one?'
                                      : 'Oops! Try again to improve!',
                                  style: TextStyle(
                                    color: _passed ? Colors.green : Colors.red,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                AnimatedBuilder(
                                  animation: _iconController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale:
                                          1.0 + (_iconController.value * 0.5),
                                      child: Icon(
                                        _passed ? Icons.star : Icons.cancel,
                                        color:
                                            _passed
                                                ? Colors.yellow
                                                : Colors.red,
                                        size: 44,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (!_passed)
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.yellow,
                                          foregroundColor: Colors.black,
                                        ),
                                        onPressed: _startChallenge,
                                        child: const Text('Try Again'),
                                      ),
                                    const SizedBox(width: 10),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.yellow,
                                        foregroundColor: Colors.black,
                                      ),
                                      onPressed: _next,
                                      child: const Text('Next'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          const SizedBox(height: 16),
                          Text(
                            'Score: $_score   |   Correct in a row: $_correctInARow',
                          ),
                        ],
                      ),
                    ),
                  ),
        ),
      ),
    );
  }
}
