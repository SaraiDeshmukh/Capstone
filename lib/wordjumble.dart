import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';

class WordJumbleExpandedPage extends StatefulWidget {
  const WordJumbleExpandedPage({super.key});

  @override
  State<WordJumbleExpandedPage> createState() => _WordJumbleExpandedPageState();
}

class _WordJumbleExpandedPageState extends State<WordJumbleExpandedPage>
    with SingleTickerProviderStateMixin {
  String currentLevel = UserSession.cefrLevel;
  List<String> currentWords = [];
  List<String> originalOrder = [];
  List<String> selectedWords = [];
  String feedback = '';
  bool isCorrect = false;
  int score = 0;
  int streak = 0;
  bool showIntro = true;
  bool showLevelUp = false;
  Timer? _timer;
  int _timeLeft = 30;
  bool _hasSubmitted = false;
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    loadNewTask();
  }

  @override
  void dispose() {
    _iconController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    _timer?.cancel();
    _timeLeft = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft == 0) {
        timer.cancel();
        setState(() {
          feedback = 'Time’s up!';
          streak = 0;
          _hasSubmitted = true;
        });
      } else {
        setState(() {
          _timeLeft--;
        });
      }
    });
  }

  void loadNewTask() {
    final available =
        jumbleTasks.where((j) => j.level == currentLevel).toList()..shuffle();
    final task = available.first;

    setState(() {
      originalOrder = task.correctOrder;
      currentWords = List<String>.from(task.words)..shuffle();
      selectedWords.clear();
      feedback = '';
      isCorrect = false;
      _hasSubmitted = false;
    });
    startTimer();
  }

  void checkAnswer() {
    _timer?.cancel();
    bool correct = listEquals(selectedWords, originalOrder);
    setState(() {
      isCorrect = correct;
      _hasSubmitted = true;
      feedback = correct ? 'Great job! You got it right!' : 'Try again!';
      if (correct) {
        score++;
        streak++;
        _iconController.forward(from: 0);
        if (streak >= 10) {
          showLevelUp = true;
        }
      } else {
        streak = 0;
        _iconController.forward(from: 0);
      }
    });
  }

  void retry() {
    setState(() {
      feedback = '';
      selectedWords.clear();
      streak = 0;
      _hasSubmitted = false;
    });
    startTimer();
  }

  void upgradeLevel() {
    _timer?.cancel();
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    int currentIndex = levels.indexOf(currentLevel);
    if (currentIndex < levels.length - 1) {
      setState(() {
        currentLevel = levels[currentIndex + 1];
        UserSession.cefrLevel = currentLevel;
        score = 0;
        streak = 0;
        showLevelUp = false;
      });
      loadNewTask();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    if (showIntro) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Word Jumble (Expanded)'),
          backgroundColor: const Color(0xFF8ACBCC),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Rearrange the words to form a meaningful sentence. Drag words to the blanks in 30 seconds, then submit.",
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text("Start Activity"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (showLevelUp) {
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
                "You've advanced to level $currentLevel!",
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: upgradeLevel,
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Word Jumble - Level $currentLevel'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Time Left: $_timeLeft seconds', style: theme.bodyLarge),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children:
                  currentWords.map((word) {
                    return Draggable<String>(
                      data: word,
                      feedback: Material(
                        color: Colors.transparent,
                        child: Chip(label: Text(word)),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.3,
                        child: Chip(label: Text(word)),
                      ),
                      child: Chip(label: Text(word)),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(
                originalOrder.length,
                (index) => DragTarget<String>(
                  builder:
                      (context, candidateData, rejectedData) => Container(
                        width: 90,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          index < selectedWords.length
                              ? selectedWords[index]
                              : '____',
                        ),
                      ),
                  onAcceptWithDetails: (data) {
                    if (selectedWords.length < originalOrder.length) {
                      onAcceptWithDetails:
                      (details) =>
                          setState(() => selectedWords.add(details.data));
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (feedback.isNotEmpty)
              Column(
                children: [
                  AnimatedBuilder(
                    animation: _iconController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_iconController.value * 0.5),
                        child: Icon(
                          isCorrect ? Icons.star : Icons.cancel,
                          color: isCorrect ? Colors.yellow : Colors.red,
                          size: 48,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    feedback,
                    style: TextStyle(
                      fontSize: 18,
                      color: isCorrect ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_hasSubmitted)
                  ElevatedButton(
                    onPressed: checkAnswer,
                    child: const Text('Submit'),
                  )
                else
                  ElevatedButton(
                    onPressed: loadNewTask,
                    child: const Text('Next'),
                  ),
                const SizedBox(width: 16),
                if (!isCorrect && feedback.isNotEmpty)
                  ElevatedButton(onPressed: retry, child: const Text('Retry')),
              ],
            ),
            const SizedBox(height: 24),
            Text('Score: $score/10', style: const TextStyle(fontSize: 16)),
            Text('Streak: $streak', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
