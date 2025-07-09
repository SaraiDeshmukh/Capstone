import 'package:flutter/material.dart';
import 'dart:math';
import 'data/model/cefr_data.dart';

class SpellingGamePage extends StatefulWidget {
  final String initialLevel;
  const SpellingGamePage({super.key, required this.initialLevel});

  @override
  State<SpellingGamePage> createState() => _SpellingGamePageState();
}

class _SpellingGamePageState extends State<SpellingGamePage>
    with SingleTickerProviderStateMixin {
  final Map<String, List<SpellingTask>> levelTasks = {};
  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  int correctStreak = 0;
  late SpellingTask currentTask;
  String userInput = '';
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  final rand = Random();
  late AnimationController _starController;

  final TextEditingController _textController = TextEditingController();
  bool inputEnabled = true;

  @override
  void initState() {
    super.initState();
    currentLevel = widget.initialLevel;
    for (final level in levels) {
      levelTasks[level] =
          spellingTasks.where((t) => t.level == level).toList()..shuffle();
    }
    _loadNextTask();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _loadNextTask() {
    final tasks = levelTasks[currentLevel]!;
    currentTask = tasks[rand.nextInt(tasks.length)];
    userInput = '';
    showFeedback = false;
    _textController.clear();
  }

  void _submitAnswer() {
    final isCorrect =
        userInput.trim().toLowerCase() == currentTask.answer.toLowerCase();
    setState(() {
      showFeedback = true;
      correct = isCorrect;
      _textController.clear();
      inputEnabled = false;
    });

    if (isCorrect) {
      correctStreak++;
      _starController.forward(from: 0);

      if (correctStreak >= 10) {
        final nextIndex = levels.indexOf(currentLevel) + 1;
        if (nextIndex < levels.length) {
          final newLevel = levels[nextIndex];
          setState(() {
            currentLevel = newLevel;
            correctStreak = 0;
          });

          showDialog(
            context: context,
            builder:
                (context) => AlertDialog(
                  title: const Text("🎉 Level Up!"),
                  content: Text(
                    "Great job! You've advanced to level $newLevel.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(_loadNextTask);
                      },
                      child: const Text("Continue"),
                    ),
                  ],
                ),
          );
        }
      }
    } else {
      correctStreak = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showIntro) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Spelling Game'),
          backgroundColor: const Color(0xFF8ACBCC),
          foregroundColor: Colors.black,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Listen, think, and type the correct spelling!\n\nGet 10 correct in a row to level up!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Spelling Game - Level $currentLevel'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentTask.prompt,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            _buildBlankBoxes(currentTask.answer),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              enabled: inputEnabled,
              onChanged: (val) => setState(() => userInput = val),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: 'Type your answer'),
            ),
            const SizedBox(height: 20),

            if (!showFeedback)
              ElevatedButton(
                onPressed: _submitAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Check Answer'),
              ),

            if (showFeedback) ...[
              AnimatedBuilder(
                animation: _starController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_starController.value * 0.5),
                    child: Icon(
                      correct ? Icons.star : Icons.cancel,
                      color: correct ? Colors.yellow : Colors.red,
                      size: 48,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                correct ? 'Great job!' : 'Oops! Try the next one.',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!correct)
                    ElevatedButton(
                      onPressed:
                          () => setState(() {
                            showFeedback = false;
                            userInput = '';
                            inputEnabled = true;
                          }),
                      child: const Text('Retry'),
                    ),
                  if (!correct) const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed:
                        () => setState(() {
                          _loadNextTask();
                          inputEnabled = true;
                        }),
                    child: const Text('Next'),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),
            Text(
              'Streak: $correctStreak',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlankBoxes(String answer) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(answer.length, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 30,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            color: index < userInput.length ? Colors.white : Colors.grey[300],
          ),
          alignment: Alignment.center,
          child: Text(
            index < userInput.length ? userInput[index].toUpperCase() : '',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        );
      }),
    );
  }
}
