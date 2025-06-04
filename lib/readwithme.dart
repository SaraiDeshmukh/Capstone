import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'cefr_data.dart';
import 'user_session.dart';

class ReadWithMePage extends StatefulWidget {
  const ReadWithMePage({super.key});

  @override
  State<ReadWithMePage> createState() => _ReadWithMePageState();
}

class _ReadWithMePageState extends State<ReadWithMePage> with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  List<CEFRActivity> _sentences = [];
  int _index = 0;
  String _spokenText = '';
  bool _isListening = false;
  bool _showIntro = true;
  int _correctInARow = 0;
  final List<String> _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _level = UserSession.cefrLevel;
  String _feedback = '';
  bool _showLevelUpScreen = false;
  bool _wasCorrect = false;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadSentences();
    _iconController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _loadSentences() {
    _sentences = cefrActivities
        .where((a) => a.level == _level)
        .map((a) => CEFRActivity(
              passage: a.passage.trim(),
              question: '',
              expectedKeywords: [],
              level: a.level,
            ))
        .toList()
      ..shuffle();
  }

  void _speakSentence() async {
    await _tts.setSpeechRate(0.4);
    await _tts.setPitch(1.0);
    await _tts.speak(_sentences[_index].passage);
  }

  void _startListening() async {
    _spokenText = '';
    final available = await _speech.initialize(
      onError: (e) => debugPrint('STT Error: $e'),
    );
    if (available) {
      _speech.listen(
        onResult: (val) => setState(() => _spokenText = val.recognizedWords),
        listenFor: const Duration(seconds: 6),
      );
      setState(() => _isListening = true);
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
    _evaluate();
  }

  void _evaluate() {
    final originalWords = _sentences[_index].passage
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ');
    final spokenWords = _spokenText
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ');

    int matchCount = 0;
    for (int i = 0; i < spokenWords.length && i < originalWords.length; i++) {
      if (spokenWords[i] == originalWords[i]) {
        matchCount++;
      }
    }

    final isPerfect = matchCount == originalWords.length;

    setState(() {
      _wasCorrect = isPerfect;
      if (isPerfect) {
        _feedback = 'Great job! You read it perfectly!';
        _correctInARow++;
        _iconController.forward(from: 0);
        if (_correctInARow >= 10) _levelUp();
      } else {
        _feedback = 'Oops! Try reading slowly and clearly.';
        _correctInARow = 0;
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextSentence() {
    setState(() {
      if (_index < _sentences.length - 1) {
        _index++;
      } else {
        _loadSentences();
        _index = 0;
      }
      _spokenText = '';
      _feedback = '';
      _wasCorrect = false;
    });
  }

  void _levelUp() {
    final current = _levels.indexOf(_level);
    if (current < _levels.length - 1) {
      _level = _levels[current + 1];
      UserSession.setCefrLevel(_level);
      _correctInARow = 0;
      _loadSentences();
      _index = 0;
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
                "👏 Congratulations!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                "You've advanced to level $_level!",
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _showIntro = true;
                    _showLevelUpScreen = false;
                  });
                },
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      );
    }

    final sentence = _sentences[_index].passage;

    return Scaffold(
      appBar: AppBar(
        title: Text('Read With Me ($_level)'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _showIntro
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Read each sentence slowly and clearly.\nThen try saying it aloud!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _showIntro = false);
                        _speakSentence();
                      },
                      child: const Text('Start Activity'),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      sentence,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _isListening ? _stopListening : _startListening,
                    icon: Icon(_isListening ? Icons.stop : Icons.mic),
                    label: Text(_isListening ? 'Stop Listening' : 'Start Reading Aloud'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '🎤 You said:',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _spokenText,
                    style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (_spokenText.isNotEmpty)
                    Text(
                      'Matched words: ${_spokenText.split(" ").where((word) => sentence.toLowerCase().contains(word.toLowerCase())).length} / ${sentence.split(" ").length}',
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 12),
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
                            fontSize: 16,
                            color: _wasCorrect ? Colors.green : Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isListening && _spokenText.isNotEmpty && !_wasCorrect)

                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _spokenText = '';
                              _feedback = '';
                              _correctInARow = 0;
                              _wasCorrect = false;
                            });
                          },
                          child: const Text('Try Again'),
                        ),
                      if (_spokenText.isNotEmpty && !_wasCorrect) const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _nextSentence,
                        child: const Text('Next Sentence'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Correct in a row: $_correctInARow',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}






