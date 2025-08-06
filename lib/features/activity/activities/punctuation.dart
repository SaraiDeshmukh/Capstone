import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart'; 
import '../../../core/local/progressmanager.dart';

class PunctuationExpressionPage extends StatefulWidget {
  const PunctuationExpressionPage({super.key});

  @override
  State<PunctuationExpressionPage> createState() =>
      _PunctuationExpressionPageState();
}

class _PunctuationExpressionPageState extends State<PunctuationExpressionPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;

  List<PunctuationItem> _questions = [];
  int _currentIndex = 0;
  int _totalCorrect = 0;
  int _totalAttempts = 0;


  FlutterTts flutterTts = FlutterTts();
  List<TextEditingController> _controllers = [];
  List<FocusNode> _focusNodes = [];
  int? _activeBlankIndex;

  bool _showIntro = true;
  bool _submitted = false;
  bool _isCorrect = false;

  final List<String> punctuationPad = [
    '.',
    ',',
    '?',
    '!',
    ':',
    ';',
    '"',
    "'",
    '(',
    ')',
    '-',
    '—',
  ];

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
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

  void _loadQuestions() {
    final pool =
        punctuationItems.where((q) => q.level == _currentLevel).toList()
          ..shuffle();
    _questions = pool.take(10).toList();
    _currentIndex = 0;
    _prepareControllers();
    _showIntro = true;
    _submitted = false;
  }

  void _prepareControllers() {
    final current = _questions[_currentIndex];
    final blankCount = current.correctPunctuation.length;

    _controllers = List.generate(blankCount, (_) => TextEditingController());
    _focusNodes = List.generate(blankCount, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) {
          setState(() => _activeBlankIndex = index);
        }
      });
      return node;
    });
  }

void _levelUp() async {
  final idx = cefrLevels.indexOf(_currentLevel);
  if (idx < cefrLevels.length - 1) {
    final newLevel = cefrLevels[idx + 1];

    // ✅ Log progress before leveling up
    await logActivityProgress(
      activity: 'Punctuation & Expression',
      category: 'Grammar',
      wpm: 0, // Not applicable
      correct: _totalCorrect,
      total: _totalAttempts,
      level: _currentLevel,
    );
final result = ActivityResult(
      activityName: 'Punctuation & Expression',
      category: SkillCategory.Grammar,
      pointsScored: _totalCorrect,
      totalPoints:_totalAttempts,
    );
    await UserProgressManager().addResult(result);

    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }

    setState(() {
      _currentLevel = newLevel;
      _totalCorrect = 0;
      _totalAttempts = 0;
      _showIntro = true;
      _submitted = false;
    });

    await UserSession.setCefrLevel(newLevel);
    await UserSession.setCorrectInARow(0);
    _loadQuestions();

    showDialog(
      context: context,
      builder: (context) => Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            "Level Up! ($_currentLevel)",
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "🎉 Great job!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "You've advanced to level $newLevel.",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("Continue"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


  void _speak(String rawSentence) async {
    String cleaned =
        rawSentence
            .replaceAll(RegExp(r'__+|\|'), '') // remove blank markers
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

    double pitch = 1.0;
    double rate = 0.48;

    if (cleaned.endsWith('!')) {
      pitch = 1.3;
      rate = 0.53;
    } else if (cleaned.endsWith('?')) {
      pitch = 1.2;
      rate = 0.51;
    }

    await flutterTts.setLanguage('en-IN');
    await flutterTts.setPitch(pitch);
    await flutterTts.setSpeechRate(rate);
    await flutterTts.setVolume(1.0);
    await flutterTts.speak(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _questions.length) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            "Punctuation & Expression ($_currentLevel)",
            style: GoogleFonts.leagueSpartan(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: const Center(
          child: Text(
            "You've completed this level! 🎉",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    if (_showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            "Punctuation & Expression ($_currentLevel)",
            style: GoogleFonts.leagueSpartan(),
          ),
          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Fill in the missing punctuation in each sentence!",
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
          ),
        ),
      );
    }

    final current = _questions[_currentIndex];
    final sentenceParts = current.sentenceWithBlanks.split(RegExp(r'__+|\|'));
    if (RegExp(r'(__+|\|)\s*$').hasMatch(current.sentenceWithBlanks)) {
      sentenceParts.add('');
    }

    final blankCount = current.correctPunctuation.length;

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Punctuation & Expression ($_currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Fill in the missing punctuation:',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: List.generate(blankCount * 2 + 1, (i) {
                    if (i.isEven) {
                      return Text(
                        sentenceParts[i ~/ 2],
                        style: const TextStyle(fontSize: 20),
                      );
                    } else {
                      final idx = i ~/ 2;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                !_submitted
                                    ? Colors.white
                                    : (_controllers[idx].text ==
                                            current.correctPunctuation[idx]
                                        ? Colors.green.shade100
                                        : Colors.red.shade100),
                            border: Border.all(color: Colors.black),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: TextField(
                            controller: _controllers[idx],
                            focusNode: _focusNodes[idx],
                            maxLength: 1,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20),
                            decoration: const InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      );
                    }
                  }),
                ),
                const SizedBox(height: 20),
                const Text('Punctuation pad:', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children:
                        punctuationPad.map((p) {
                          return OutlinedButton(
                            onPressed: () {
                              if (_activeBlankIndex != null) {
                                setState(() {
                                  _controllers[_activeBlankIndex!].text = p;
                                });
                              }
                            },
                            child: Text(
                              p,
                              style: const TextStyle(fontSize: 20),
                            ),
                          );
                        }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                if (!_submitted)
                  ElevatedButton(
                    onPressed: () {
                      final entered =
                          _controllers.map((c) => c.text.trim()).toList();
                      final expected = current.correctPunctuation;

                      final correct =
                          entered.length == expected.length &&
                          List.generate(
                            expected.length,
                            (i) => entered[i] == expected[i],
                          ).every((v) => v);
_totalAttempts++;
                      setState(() {
                        _submitted = true;
                        _isCorrect = correct;
                        if (correct) _totalCorrect++;
                        _iconController.forward(from: 0);
                      });
                    },
                    child: const Text("Submit"),
                  )
                else ...[
                  AnimatedBuilder(
                    animation: _iconController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_iconController.value * 0.5),
                        child: Icon(
                          _isCorrect ? Icons.star : Icons.cancel,
                          color: _isCorrect ? Colors.yellow : Colors.red,
                          size: 48,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isCorrect
                        ? 'Great job! You got it right!'
                        : 'Try again! You can do it!',
                    style: TextStyle(
                      fontSize: 18,
                      color: _isCorrect ? Colors.green : Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isCorrect)
                        ElevatedButton(
                          onPressed: () => setState(() => _submitted = false),
                          child: const Text("Try Again"),
                        ),
                      if (!_isCorrect) const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () async {
                          if (_isCorrect) {
                            final newStreak = UserSession.correctInARow + 1;
                            await UserSession.setCorrectInARow(newStreak);
                            if (newStreak >= 10) {
                              _levelUp();
                            } else {
                              setState(() {
                                _currentIndex++;
                                _submitted = false;
                                _prepareControllers();
                              });
                            }
                          } else {
                            await UserSession.setCorrectInARow(0);
                            setState(() {
                              _currentIndex++;
                              _submitted = false;
                              _prepareControllers();
                            });
                          }
                        },
                        child: const Text("Next"),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _speak(current.sentenceWithBlanks),
                  child: const Text('Hear the sentence'),
                ),
                const SizedBox(height: 20),
                Text(
                  'Streak: ${UserSession.correctInARow} |   Score: $_totalCorrect',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
