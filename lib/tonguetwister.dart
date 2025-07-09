import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'core/local/user_session.dart';
import 'data/model/cefr_data.dart';

class TongueTwisterChallenge extends StatefulWidget {
  const TongueTwisterChallenge({super.key});

  @override
  State<TongueTwisterChallenge> createState() => _TongueTwisterChallengeState();
}

class _TongueTwisterChallengeState extends State<TongueTwisterChallenge> {
  final FlutterTts _tts = FlutterTts();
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
  int _currentIndex = 0;
  String _currentLevel = UserSession.cefrLevel;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<TongueTwister> _twisters = [];

  @override
  void initState() {
    super.initState();
    _loadTwisters();
    _initSpeech();
  }

  void _loadTwisters() {
    _twisters =
        tongueTwisters.where((t) => t.level == _currentLevel).toList()
          ..shuffle();
    _currentIndex = 0;
    _correctInARow = 0;
    _spokenText = '';
    _accuracy = 0;
    _wps = 0;
    _submitted = false;
    _passed = false;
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
    await _speak("Repeat after me");
    await Future.delayed(const Duration(milliseconds: 500));
    await _speak(text);

    _startTime = DateTime.now();
    _spokenText = '';
    _submitted = false;

    _speech.listen(
      onResult:
          (result) => setState(() => _spokenText = result.recognizedWords),
      listenFor: const Duration(seconds: 8),
      pauseFor: const Duration(seconds: 2),
      partialResults: false,
      localeId: 'en_US',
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
      _accuracy = (matched / targetWords.length) * 100;
      _wps = spokenWords.length / (duration.inMilliseconds / 1000);
      _submitted = true;
      _passed = _accuracy >= 80 && _wps >= 2.0;
    });

    if (_passed) {
      _correctInARow++;
      if (_correctInARow >= 10) _levelUp();
    } else {
      _correctInARow = 0;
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

  void _levelUp() {
    int index = levels.indexOf(_currentLevel);
    if (index < levels.length - 1) {
      _currentLevel = levels[index + 1];
      UserSession.setCefrLevel(_currentLevel);
      setState(() => _showLevelUpScreen = true);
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
          backgroundColor: const Color.fromARGB(255, 41, 158, 146),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Amazing!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                "You've reached level $_currentLevel!",
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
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
      );
    }

    final twister = _twisters[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Tongue Twister Challenge ($_currentLevel)'),
        backgroundColor: const Color.fromARGB(255, 41, 158, 146),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child:
              _showIntro
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Listen and repeat each tongue twister clearly and quickly!',
                        style: TextStyle(fontSize: 20),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => setState(() => _showIntro = false),
                        child: const Text('Start Activity'),
                      ),
                    ],
                  )
                  : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        twister.text,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.mic),
                            label: Text(_isListening ? 'Stop' : 'Start'),
                            onPressed:
                                _isListening ? _stopChallenge : _startChallenge,
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.volume_up),
                            label: const Text('Hear the tongue twister.'),
                            onPressed: () => _speak(twister.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_spokenText.isNotEmpty || _submitted)
                        Column(
                          children: [
                            Text(
                              '🔊 You said: $_spokenText',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your accuracy is ${_accuracy.toStringAsFixed(0)}%!',
                            ),
                            Text(
                              'Your speed is ${_wps.toStringAsFixed(2)} words per second!',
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
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (!_passed)
                                  ElevatedButton(
                                    onPressed: _startChallenge,
                                    child: const Text('🔁 Try Again'),
                                  ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: _next,
                                  child: const Text('➡️ Next'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      Text('Correct in a row: $_correctInARow'),
                    ],
                  ),
        ),
      ),
    );
  }
}
