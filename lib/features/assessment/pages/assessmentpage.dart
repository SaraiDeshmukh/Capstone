// Updated Assessment Page: fixes spelling index error, adds proper flow for comprehension with separate text
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:math';
import '../../../cefr_data.dart';
import '../../../user_session.dart';

class UnifiedAssessmentStepper extends StatefulWidget {
  const UnifiedAssessmentStepper({super.key});

  @override
  State<UnifiedAssessmentStepper> createState() =>
      _UnifiedAssessmentStepperState();
}

class _UnifiedAssessmentStepperState extends State<UnifiedAssessmentStepper> {
  int _currentStep = 0;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenText = '';
  String _comprehensionAnswer = '';
  bool _isComprehension = false;
  bool _hasReadComprehensionText = false;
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
    setState(() => _isListening = false);
  }

  int _evaluatePronunciation(String passage) {
    final spoken = _spokenText.toLowerCase().trim();
    final target = passage.toLowerCase().trim();
    final spokenWords = spoken.split(' ');
    final targetWords = target.split(' ');
    int matchCount = 0;
    for (int i = 0; i < spokenWords.length && i < targetWords.length; i++) {
      if (spokenWords[i] == targetWords[i]) matchCount++;
    }
    return ((matchCount / targetWords.length) * 40).round();
  }

  int _evaluateSpeed() {
    if (_startTime == null || _endTime == null) return 0;
    final seconds = _endTime!.difference(_startTime!).inSeconds;
    final wordCount = _spokenText.split(' ').length;
    final wpm = (wordCount / seconds) * 60;
    if (wpm >= 90) return 20;
    if (wpm >= 70) return 17;
    if (wpm >= 50) return 13;
    if (wpm >= 30) return 8;
    return 4;
  }

  int _evaluateComprehension(List<String> keywords) {
    int match = 0;
    for (var keyword in keywords) {
      if (_comprehensionAnswer.toLowerCase().contains(keyword)) match++;
    }
    return (match / keywords.length * 20).round();
  }

  int _evaluateSpelling(String input, String answer) =>
      input.toLowerCase() == answer ? 20 : 10;

  int _evaluateJumble(List<String> userOrder, List<String> correctOrder) {
    int match = 0;
    for (int i = 0; i < correctOrder.length && i < userOrder.length; i++) {
      if (userOrder[i] == correctOrder[i]) match++;
    }
    return ((match / correctOrder.length) * 20).round();
  }

  void _nextStep() {
    setState(() {
      if (_currentStep == 1 && readingIndex < 6) {
        pronunciationScores.add(
          _evaluatePronunciation(readingTasks[readingIndex].passage),
        );
        speedScores.add(_evaluateSpeed());
        readingIndex++;
        if (readingIndex < 6) return;
      } else if (_currentStep == 2 && comprehensionIndex < 6) {
        if (_hasReadComprehensionText) {
          comprehensionScores.add(
            _evaluateComprehension(
              comprehensionTasks[comprehensionIndex].expectedKeywords,
            ),
          );
          comprehensionIndex++;
          _hasReadComprehensionText = false;
          if (comprehensionIndex < 6) return;
        } else {
          _hasReadComprehensionText = true;
          return;
        }
      } else if (_currentStep == 3 && spellingIndex < 6) {
        spellingScores.add(
          _evaluateSpelling(
            spellingInputs[spellingIndex],
            spellingTasksSelected[spellingIndex].answer,
          ),
        );
        spellingIndex++;
        if (spellingIndex < 6) return;
      } else if (_currentStep == 4 && jumbleIndex < 6) {
        grammarScores.add(
          _evaluateJumble(
            jumbledUserOrders[jumbleIndex],
            jumbleTasksSelected[jumbleIndex].correctOrder,
          ),
        );
        jumbleIndex++;
        if (jumbleIndex < 6) return;
      }
      _currentStep++;
    });
  }

  String _mapCEFRLevel(int total) {
    final percent = (total / 600) * 100;
    if (percent < 40) return 'A1';
    if (percent < 60) return 'A2';
    if (percent < 75) return 'B1';
    if (percent < 90) return 'B2';
    if (percent < 100) return 'C1';
    return 'C2';
  }

  @override
  Widget build(BuildContext context) {
    final total =
        pronunciationScores.fold(0, (a, b) => a + b) +
        speedScores.fold(0, (a, b) => a + b) +
        spellingScores.fold(0, (a, b) => a + b) +
        grammarScores.fold(0, (a, b) => a + b) +
        comprehensionScores.fold(0, (a, b) => a + b);
    final level = _mapCEFRLevel(total.toInt());
    UserSession.cefrLevel = level;

    return Scaffold(
      appBar: AppBar(
        title: const Text("CEFR Assessment"),
        backgroundColor: Colors.teal[300],
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: _currentStep < 5 ? _nextStep : null,
        controlsBuilder:
            (context, _) =>
                _currentStep < 5
                    ? ElevatedButton(
                      onPressed: _nextStep,
                      child: const Text('Next'),
                    )
                    : const SizedBox(),
        steps: [
          Step(
            title: const Text('Welcome'),
            content: const Text("Let’s start your fun assessment!"),
          ),
          Step(
            title: const Text('Reading'),
            content: Column(
              children: [
                Text(
                  readingIndex < 6
                      ? readingTasks[readingIndex].passage
                      : 'Done!',
                ),
                ElevatedButton.icon(
                  onPressed: _isListening ? _stopListening : _startListening,
                  icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                  label: Text(_isListening ? 'Stop' : 'Start Reading'),
                ),
                Text('Spoken: $_spokenText'),
              ],
            ),
          ),
          Step(
            title: const Text('Comprehension'),
            content: Column(
              children: [
                if (!_hasReadComprehensionText) ...[
                  Text(
                    comprehensionIndex < 6
                        ? comprehensionTasks[comprehensionIndex].passage
                        : 'Done!',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed:
                        () => setState(() => _hasReadComprehensionText = true),
                    child: const Text("Done Reading"),
                  ),
                ] else ...[
                  Text(
                    comprehensionIndex < 6
                        ? comprehensionTasks[comprehensionIndex].question
                        : 'Done!',
                  ),
                  ElevatedButton.icon(
                    onPressed:
                        _isListening
                            ? _stopListening
                            : () {
                              setState(() => _isComprehension = true);
                              _startListening();
                            },
                    icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                    label: Text(_isListening ? 'Stop' : 'Answer'),
                  ),
                  Text('Answer: $_comprehensionAnswer'),
                ],
              ],
            ),
          ),
          Step(
            title: const Text('Spelling'),
            content:
                spellingIndex < 6
                    ? Column(
                      children: [
                        Text(spellingTasksSelected[spellingIndex].prompt),
                        TextField(
                          onChanged:
                              (val) => spellingInputs[spellingIndex] = val,
                        ),
                      ],
                    )
                    : const Text("Done!"),
          ),
          Step(
            title: const Text('Word Jumble'),
            content: Column(
              children: [Wrap(spacing: 8, children: jumbledIndexSafeButtons())],
            ),
          ),
          Step(
            title: const Text('Results'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Pronunciation Total: ${pronunciationScores.fold(0, (a, b) => a + b)}",
                ),
                Text("Speed Total: ${speedScores.fold(0, (a, b) => a + b)}"),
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
                  "Total Score: $total / 600",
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
                      ? 'Outstanding! Keep exploring new challenges.'
                      : 'Want to level up? Try our fun activities to improve.',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/activities');
                  },
                  child: const Text("Try Activities"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> jumbledIndexSafeButtons() {
    if (jumbleIndex >= jumbledWords.length) return [];
    return jumbledWords[jumbleIndex]
        .map(
          (word) => ElevatedButton(
            onPressed:
                () => setState(() {
                  jumbledUserOrders[jumbleIndex].add(word);
                  jumbledWords[jumbleIndex].remove(word);
                }),
            child: Text(word),
          ),
        )
        .toList();
  }
}
