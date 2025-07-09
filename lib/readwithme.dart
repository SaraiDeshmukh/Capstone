import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

class ReadWithMePage extends StatefulWidget {
  const ReadWithMePage({super.key});

  @override
  State<ReadWithMePage> createState() => _ReadWithMePageState();
}

class _ReadWithMePageState extends State<ReadWithMePage>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  List<CEFRActivity> _sentences = [];
  int _index = 0;
  String _spokenText = '';
  bool _isListening = false;
  bool _showIntro = true;
  int _correctInARow = 0;
  int _totalCorrect = 0;
  final List<String> _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _level = UserSession.cefrLevel;
  String _feedback = '';
  bool _showLevelUpScreen = false;
  bool _wasCorrect = false;
  DateTime? _startTime;
  DateTime? _endTime;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadSentences();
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

  void _loadSentences() {
    _sentences =
        cefrActivities
            .where((a) => a.level == _level)
            .map(
              (a) => CEFRActivity(
                passage: a.passage.trim(),
                question: '',
                expectedKeywords: [],
                level: a.level,
              ),
            )
            .toList()
          ..shuffle();
  }

  void _speakSentence() async {
    await _tts.setSpeechRate(0.4);
    await _tts.setPitch(1.0);
    await _tts.speak(_sentences[_index].passage);
  }

  void _startListening() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        debugPrint('STT Status: $status');
        if (status == 'notListening') {
          setState(() => _isListening = false); // ✅ Fix 2
        } else if (status == 'listening') {
          setState(() => _isListening = true);
        }
      },
      onError: (e) => debugPrint('STT Error: $e'),
    );

    if (available) {
      _startTime = DateTime.now();

      _speech.listen(
        onResult: (val) {
          setState(
            () => _spokenText = val.recognizedWords,
          ); // ✅ Fix 3: do not clear spokenText
        },
        listenFor: const Duration(seconds: 120), // ✅ Fix 1: longer time
      );

      setState(() => _isListening = true);
    }
  }

  void _stopListening() {
    _speech.stop();
    _endTime = DateTime.now();
    setState(() => _isListening = false);
    _evaluate();
  }

  void _evaluate() {
    final targetWords = _sentences[_index].passage
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ');

    final spokenWords = _spokenText
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ');

    final durationSeconds =
        _endTime?.difference(_startTime ?? DateTime.now()).inSeconds ?? 1;
    final wordCount = _spokenText.trim().split(RegExp(r'\s+')).length;
    final wpm = (wordCount / durationSeconds) * 60;
    print('WPM: $wpm');

    int matchCount = 0;
    for (int i = 0; i < spokenWords.length && i < targetWords.length; i++) {
      if (spokenWords[i] == targetWords[i]) {
        matchCount++;
      }
    }

    // Compute final accuracy ratio
    final totalWords = max(
      targetWords.length,
      spokenWords.length,
    ); // penalizes extra words
    final accuracy = matchCount / totalWords;

    final isPerfect = accuracy >= 0.95;

    setState(() {
      _wasCorrect = isPerfect;
      if (isPerfect) {
        _feedback = 'Great job! You read it perfectly!';
        _correctInARow++;
        _totalCorrect++;
        _iconController.forward(from: 0);
        if (_correctInARow >= 10) _levelUp();
      } else {
        _feedback = 'Oops! Try reading slowly and clearly.';
        _correctInARow = 0;
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextSentence() async {
    // Stop listening & evaluate if still active
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      _evaluate(); // 🔥 Force evaluate whatever was captured

      // 🧠 Wait briefly so feedback & animation can show
      await Future.delayed(const Duration(milliseconds: 1200));
    }
    await _speech.cancel(); // 🧠 Clear backlog regardless
    _spokenText = '';

    setState(() {
      _spokenText = '';
      _feedback = '';
      _wasCorrect = false;

      if (_index < _sentences.length - 1) {
        _index++;
      } else {
        _loadSentences();
        _index = 0;
      }
    });

    _speakSentence();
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Read With Me ($_level)',
          style: GoogleFonts.leagueSpartan(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFC77DFF), // Purple
        foregroundColor: Colors.black,
      ),
      body: Container(
        color: const Color(0xFFA0E7E5), // Outer CEFR-blue background
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB5E8), // Inner pink card
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              color: const Color(0xFFA0E7E5), // Aqua blue background
              child: Padding(
                padding: const EdgeInsets.all(24),
                child:
                    _showIntro
                        ? Container(
                          color: const Color(
                            0xFFA0E7E5,
                          ), // Outer CEFR-blue background
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.symmetric(
                                vertical: 24,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB5E8), // Pink box
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '📖 Read With Me!',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Read each sentence slowly and clearly.\nThen try saying it aloud!',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() => _showIntro = false);
                                      _speakSentence();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: const Text('Start Activity'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB5E8), // pink box
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _sentences[_index].passage,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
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
                                          : 'Start Reading Aloud',
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    '🎤 You said:',
                                    style: TextStyle(fontSize: 16),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    _spokenText,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  if (_spokenText.isNotEmpty)
                                    Text(
                                      'Matched words: ${_spokenText.split(" ").where((word) => _sentences[_index].passage.toLowerCase().contains(word.toLowerCase())).length} / ${_sentences[_index].passage.split(" ").length}',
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
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (!_isListening &&
                                    _spokenText.isNotEmpty &&
                                    !_wasCorrect)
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
                                if (_spokenText.isNotEmpty && !_wasCorrect)
                                  const SizedBox(width: 16),
                                ElevatedButton(
                                  onPressed: _nextSentence,
                                  child: const Text('Next Sentence'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Correct in a row: $_correctInARow   |   Correct: $_totalCorrect / ${_index + 1}',
                              style: const TextStyle(fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
