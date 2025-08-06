import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:lottie/lottie.dart';
import 'dart:math';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:google_fonts/google_fonts.dart';

class UnifiedAssessmentStepper extends StatefulWidget {
  const UnifiedAssessmentStepper({super.key});

  @override
  State<UnifiedAssessmentStepper> createState() =>
      _UnifiedAssessmentStepperState();
    
}

class _UnifiedAssessmentStepperState extends State<UnifiedAssessmentStepper>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenText = '';
  String _comprehensionAnswer = '';
  bool _isComprehension = false;
  bool _hasReadComprehensionText = false;
  bool _showLottie = false;
  bool _showFeedbackIcon = false;
  bool _lastAnswerCorrect = false;

  late AnimationController _feedbackController;

  DateTime? _startTime;
  DateTime? _endTime;
  double _confidence = 1.0;

  List<CEFRActivity> readingTasks = [];
  List<CEFRActivity> comprehensionTasks = [];
  List<SpellingTask> spellingTasksSelected = [];
  List<JumbleTask> jumbleTasksSelected = [];
  List<String> spellingInputs = List.filled(6, '');
  List<List<String>> jumbledUserOrders = List.generate(6, (_) => []);
  List<List<String>> jumbledWords = [];

  String _normalize(String text) {
  return text
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s]'), '') // Removes punctuation
      .trim();
}


  void _clearSpeechFields() {
    // Stop any active listening
    if (_isListening) {
      _speech.stop();
    }

    // Clear all speech-related state
    setState(() {
      _spokenText = '';
      _comprehensionAnswer = '';
      _isListening = false;
      _isComprehension = false;
      _confidence = 1.0;
    });
  }

  void _tryAgain() {
    _clearSpeechFields();
    // Reset any timing if needed
    _startTime = null;
    _endTime = null;
  }

  // Add TextEditingController for better input management
  final List<TextEditingController> _spellingControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  List<int> pronunciationScores = [];
  List<int> speedScores = [];
  List<int> spellingScores = [];
  List<int> grammarScores = [];
  List<int> comprehensionScores = [];

  int readingIndex = 0;
  int comprehensionIndex = 0;
  int spellingIndex = 0;
  int jumbleIndex = 0;

  @override
  void initState() {
    super.initState();
    final rand = Random();
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

    readingTasks =
        levels
            .map(
              (level) =>
                  (cefrActivities.where((a) => a.level == level).toList()
                        ..shuffle())
                      .first,
            )
            .toList();
    comprehensionTasks =
        levels
            .map(
              (level) =>
                  (cefrActivities.where((a) => a.level == level).toList()
                        ..shuffle())
                      .last,
            )
            .toList();
    spellingTasksSelected =
        levels
            .map(
              (level) =>
                  (spellingTasks.where((t) => t.level == level).toList()
                        ..shuffle())
                      .first,
            )
            .toList();
    jumbleTasksSelected =
        levels
            .map(
              (level) =>
                  (jumbleTasks.where((j) => j.level == level).toList()
                        ..shuffle())
                      .first,
            )
            .toList();
    jumbledWords =
        jumbleTasksSelected
            .map((j) => List<String>.from(j.words)..shuffle())
            .toList();

    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    // Dispose all text controllers
    for (var controller in _spellingControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showFeedback(bool correct) {
    setState(() {
      _lastAnswerCorrect = correct;
      _showFeedbackIcon = true;
    });
    _feedbackController.forward(from: 0);
    Future.delayed(const Duration(seconds: 1), () {
      setState(() => _showFeedbackIcon = false);
    });
  }

  void _nextStep() {
    setState(() {
      if (_currentStep == 1 && readingIndex < 6) {
        final score = _evaluatePronunciation(
          readingTasks[readingIndex].passage,
        );
        pronunciationScores.add(score);
        _showFeedback(score >= 5);
        readingIndex++;
        if (readingIndex < 6) {
          // Properly clear speech fields when moving to next reading task
          _clearSpeechFields();
          return;
        }
      } else if (_currentStep == 2 && comprehensionIndex < 6) {
        if (_hasReadComprehensionText) {
          final score = _evaluateComprehension(
            comprehensionTasks[comprehensionIndex].expectedKeywords,
          );
          comprehensionScores.add(score);
          _showFeedback(score >= 5);
          comprehensionIndex++;
          _hasReadComprehensionText = false;
          if (comprehensionIndex < 6) {
            // Properly clear speech fields when moving to next comprehension task
            _clearSpeechFields();
            return;
          }
        } else {
          _hasReadComprehensionText = true;
          return;
        }
      } else if (_currentStep == 3 && spellingIndex < 6) {
        final input = spellingInputs[spellingIndex];
        final answer = spellingTasksSelected[spellingIndex].answer;
        final score =
            input.trim().isEmpty ? 0 : _evaluateSpelling(input, answer);
        spellingScores.add(score);
        _showFeedback(score >= 2);
        spellingIndex++;
        if (spellingIndex < 6) {
          spellingInputs[spellingIndex] = '';
          _spellingControllers[spellingIndex].clear();
        }
        if (spellingIndex < 6) return;
      } else if (_currentStep == 4 && jumbleIndex < 6) {
        final score = _evaluateJumble(
          jumbledUserOrders[jumbleIndex],
          jumbleTasksSelected[jumbleIndex].correctOrder,
        );
        grammarScores.add(score);
        _showFeedback(score >= 4);
        jumbleIndex++;
        if (jumbleIndex < 6) return;
      }

      if (_currentStep == 4 && jumbleIndex == 6) {
        _showLottie = true;
        Future.delayed(const Duration(seconds: 3), () {
          setState(() {
            _showLottie = false;
            _currentStep++;
          });
        });
        return;
      }

      _currentStep++;
    });
  }

Widget _buildFeedbackIcon() {
  return _showFeedbackIcon
      ? Positioned(
          top: 500,
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _feedbackController,
                builder: (context, child) => Transform.scale(
                  scale: 1 + (_feedbackController.value * 0.5),
                  child: Icon(
                    _lastAnswerCorrect ? Icons.star : Icons.cancel,
                    color: _lastAnswerCorrect ? Colors.yellow : Colors.red,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _lastAnswerCorrect
                    ? 'Great job!'
                    : 'You can try again to get a perfect score.',
                style: TextStyle(
                  color: _lastAnswerCorrect ? Colors.yellow[700] : Colors.red[700],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        )
      : const SizedBox();
}


  void _startListening() async {
    _spokenText = '';
    _comprehensionAnswer = '';
    bool available = await _speech.initialize(
      onStatus: (val) => setState(() => _isListening = val == 'listening'),
      onError: (val) => print('Error: $val'),
    );
    if (available) {
      _speech.listen(
        onResult: (val) {
          setState(() {
            if (_isComprehension) {
              _comprehensionAnswer = val.recognizedWords;
            } else {
              _spokenText = val.recognizedWords;
            }
            _confidence = val.confidence;
          });
        },
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    _endTime = DateTime.now();
    setState(() => _isListening = false);
  }

  int _evaluatePronunciation(String passage) {
  final spoken = _normalize(_spokenText);
  final target = _normalize(passage);
  final spokenWords = spoken.split(' ');
  final targetWords = target.split(' ');

  int matchCount = 0;
  for (int i = 0; i < spokenWords.length && i < targetWords.length; i++) {
    if (spokenWords[i] == targetWords[i]) matchCount++;
  }

  return ((matchCount / targetWords.length) * 5).round();
}



  int _evaluateComprehension(List<String> keywords) {
  int match = 0;
  for (var keyword in keywords) {
    if (_comprehensionAnswer.toLowerCase().contains(keyword)) match++;
  }
  return (match / keywords.length * 5).round(); // Max 5 points per comprehension question
}


 int _evaluateSpelling(String input, String answer) {
  return input.toLowerCase() == answer.toLowerCase() ? 2 : 0; // Max 2 points per spelling question
}


 int _evaluateJumble(List<String> userOrder, List<String> correctOrder) {
  int match = 0;
  for (int i = 0; i < correctOrder.length && i < userOrder.length; i++) {
    if (userOrder[i] == correctOrder[i]) match++;
  }
  return ((match / correctOrder.length) * 4).round(); // Max 4 points per jumble question
}


  String _mapCEFRLevel(int total) {
  if (total <= 16) return 'A1';
  if (total <= 32) return 'A2';
  if (total <= 48) return 'B1';
  if (total <= 64) return 'B2';
  if (total <= 80) return 'C1';
  return 'C2';
}
 // calculating cefr here

  @override
  Widget build(BuildContext context) {
    final total =
        pronunciationScores.fold(0, (a, b) => a + b) +
        speedScores.fold(0, (a, b) => a + b) +
        spellingScores.fold(0, (a, b) => a + b) +
        grammarScores.fold(0, (a, b) => a + b) +
        comprehensionScores.fold(0, (a, b) => a + b);
    final level = _mapCEFRLevel(total.toInt());
    UserSession.cefrLevel = level; // cefr being called

    return Container(
      color: const Color(0xFFA0E7E5),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "CEFR Assessment",
            style: GoogleFonts.leagueSpartan(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          backgroundColor: const Color(0xFFC77DFF),
        ),
        body: Stack(
          alignment: Alignment.center,
          children: [
            Stepper(
              key: ValueKey(_currentStep),
              type: StepperType.horizontal,
              currentStep: _currentStep,
              onStepContinue: _currentStep < 5 ? _nextStep : null,
              controlsBuilder:
                  (context, _) =>
                      _currentStep < 5
                          ? Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFBE0B),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: _nextStep,
                              child: const Text("Next!"),
                            ),
                          )
                          : const SizedBox(),
              steps: [
                Step(
                  title: const Text('Welcome'),
                  content: _buildContainer(
                    const Text(
                      "Ready to go on an adventure? Let's start your assessment!",
                    ),
                  ),
                ),
                Step(
                  title: const Text('Reading'),
                  content: _buildContainer(
                    Column(
                      children: [
                        Text(
                          "Read this passage aloud as clear as you can!",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          readingIndex < 6
                              ? readingTasks[readingIndex].passage
                              : 'Done!',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed:
                                  _isListening
                                      ? _stopListening
                                      : () {
                                        _startTime = DateTime.now();
                                        _startListening();
                                      },
                              icon: Icon(
                                _isListening ? Icons.mic_off : Icons.mic,
                              ),
                              label: Text(
                                _isListening
                                    ? 'Stop Speaking'
                                    : 'Start Speaking',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _isListening ? Colors.red : Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: _tryAgain,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Text(
                            'Spoken: $_spokenText',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Step(
                  title: const Text('Comprehension'),
                  content: _buildContainer(
                    Column(
                      children: [
                        Text(
                          "Read and answer the question in full sentences.",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),

                        if (!_hasReadComprehensionText) ...[
                          Text(
                            comprehensionIndex < 6
                                ? comprehensionTasks[comprehensionIndex].passage
                                : 'Done!',
                          ),
                          const SizedBox(
                            height: 8,
                          ), // add this line above the button
                          ElevatedButton(
                            onPressed:
                                () => setState(
                                  () => _hasReadComprehensionText = true,
                                ),
                            child: const Text("Done Reading"),
                          ),
                        ] else ...[
                          Text(
                            comprehensionIndex < 6
                                ? comprehensionTasks[comprehensionIndex]
                                    .question
                                : 'Done!',
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed:
                                    _isListening
                                        ? _stopListening
                                        : () {
                                          setState(
                                            () => _isComprehension = true,
                                          );
                                          _startListening();
                                        },
                                icon: Icon(
                                  _isListening ? Icons.mic_off : Icons.mic,
                                ),
                                label: Text(
                                  _isListening
                                      ? 'Stop Speaking'
                                      : 'Start Speaking',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      _isListening ? Colors.red : Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton.icon(
                                onPressed: _tryAgain,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Try Again'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Text(
                              'Answer: $_comprehensionAnswer',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Step(
                  title: const Text('Spelling'),
                  content: _buildContainer(
                    spellingIndex < 6
                        ? Column(
                          children: [
                            Text(
                              "Fill in the blanks to spell the correct word!",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),

                            Text(spellingTasksSelected[spellingIndex].prompt),
                            const SizedBox(height: 16),
                            _buildBlankBoxes(
                              spellingTasksSelected[spellingIndex].answer,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _spellingControllers[spellingIndex],
                              onChanged:
                                  (val) => setState(
                                    () => spellingInputs[spellingIndex] = val,
                                  ),
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                hintText: 'Type your answer',
                              ),
                            ),
                          ],
                        )
                        : const Text("Done!"),
                  ),
                ),
                Step(
                  title: const Text('Word Jumble'),
                  content: _buildContainer(
                    Column(
                      children: [
                        Text(
                          " Arrange the words to make a correct sentence! Think carefully, you only get once chance.",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildDragAndDropJumble(),
                      ],
                    ),
                  ),
                ),

                Step(
                  title: const Text('Results'),
                  content: _buildContainer(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Pronunciation Total: ${pronunciationScores.fold(0, (a, b) => a + b)}",
                        ),
                        Text(
                          "Spelling Total: ${spellingScores.fold(0, (a, b) => a + b)}",
                        ),
                        Text(
                          "Grammar Total: ${grammarScores.fold(0, (a, b) => a + b)}",
                        ),
                        Text(
                          "Comprehension Total: ${comprehensionScores.fold(0, (a, b) => a + b)}",
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Total Score: $total / 96",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Your CEFR Level: $level",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          level == 'C2'
                              ? '🌟 Outstanding! Keep exploring new challenges.'
                              : '🚀 Want to level up? Try our fun activities to improve.',
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed:
                              () => Navigator.pushReplacementNamed(
                                context,
                                '/activities',
                              ),
                          child: const Text("Try Activities"),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.login),
                          onPressed:
                              () => Navigator.pushNamed(context, '/signup'),
                          label: const Text(
                            "Login/Signup to save your results",
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF80ED99),
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_showLottie)
              Positioned.fill(
                child: Lottie.asset(
                  'assets/confetti.json',
                  repeat: false,
                  fit: BoxFit.cover,
                ),
              ),
            _buildFeedbackIcon(),
          ],
        ),
      ),
    );
  }

  Widget _buildContainer(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 181, 187),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }

  Widget _buildBlankBoxes(String answer) {
    final input = spellingInputs[spellingIndex];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(answer.length, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 30,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            color: i < input.length ? Colors.white : Colors.grey[300],
          ),
          alignment: Alignment.center,
          child: Text(
            i < input.length ? input[i].toUpperCase() : '',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        );
      }),
    );
  }

  Widget _buildDragAndDropJumble() {
    if (jumbleIndex >= jumbledWords.length) return const Text("Done!");
    final correctAnswer = jumbleTasksSelected[jumbleIndex].correctOrder;
    final currentPlaced = jumbledUserOrders[jumbleIndex];
    final currentAvailable = jumbledWords[jumbleIndex];

    return Column(
      children: [
        // Horizontal row of drop targets (blanks)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              correctAnswer.length,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: DragTarget<String>(
                  onAccept:
                      (data) => setState(() {
                        currentPlaced.add(data);
                        currentAvailable.remove(data);
                      }),
                  builder:
                      (context, candidateData, rejectedData) => Container(
                        constraints: const BoxConstraints(
                          minWidth: 60,
                          maxWidth: 120,
                        ),
                        height: 45,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              i < currentPlaced.length
                                  ? Colors.teal[100]
                                  : Colors.grey[200],
                          border: Border.all(color: Colors.black, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          i < currentPlaced.length ? currentPlaced[i] : '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Horizontal row of draggable tiles
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:
                currentAvailable
                    .map(
                      (word) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: Draggable<String>(
                          data: word,
                          feedback: Material(
                            color: Colors.transparent,
                            child: _letterTile(word),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.4,
                            child: _letterTile(word),
                          ),
                          child: _letterTile(word),
                        ),
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    );
  }

  Widget _letterTile(String letter) {
    return Container(
      constraints: const BoxConstraints(minWidth: 60, maxWidth: 120),
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.teal.shade300,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.teal.shade600, width: 2),
      ),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}  