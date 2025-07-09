import 'package:flutter/material.dart';
import 'data/model/cefr_data.dart';
import 'core/local/user_session.dart';

class JumbledSpellingPage extends StatefulWidget {
  const JumbledSpellingPage({super.key});

  @override
  State<JumbledSpellingPage> createState() => _JumbledSpellingPageState();
}

class _JumbledSpellingPageState extends State<JumbledSpellingPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  List<SpellingTask> levelWords = [];
  int correctInARow = 0;
  int currentIndex = 0;
  List<String> shuffledLetters = [];
  List<String> placedLetters = [];
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  late AnimationController _starController;

  @override
  void initState() {
    super.initState();
    currentLevel = UserSession.cefrLevel;
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _loadNewQuestionSet();
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _loadNewQuestionSet() {
    final pool =
        spellingTasks.where((w) => w.level == currentLevel).toList()..shuffle();
    levelWords = pool.take(10).toList();
    currentIndex = 0;
    correctInARow = 0;
    _loadCurrentWord();
  }

  void _loadCurrentWord() {
    final word = levelWords[currentIndex].answer;
    shuffledLetters = word.split('')..shuffle();
    placedLetters = List.filled(word.length, '');
    showFeedback = false;
    correct = false;
  }

  void _checkAnswer() {
    final answer = levelWords[currentIndex].answer;
    final userInput = placedLetters.join();
    final isCorrect = userInput == answer;

    setState(() {
      showFeedback = true;
      correct = isCorrect;
    });

    if (isCorrect) {
      correctInARow++;
      _starController.forward(from: 0);
      if (correctInARow >= 10) _levelUp();
    } else {
      correctInARow = 0;
    }
  }

  void _retry() {
    setState(() {
      placedLetters = List.filled(placedLetters.length, '');
      showFeedback = false;
    });
  }

  void _nextQuestion() {
    setState(() {
      currentIndex = (currentIndex + 1) % levelWords.length;
      _loadCurrentWord();
    });
  }

  void _levelUp() {
    final idx = cefrLevels.indexOf(currentLevel);
    if (idx < cefrLevels.length - 1) {
      final newLevel = cefrLevels[idx + 1];
      setState(() {
        currentLevel = newLevel;
        UserSession.cefrLevel = newLevel;
        correctInARow = 0;
      });

      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("🎉 Level Up!"),
              content: Text("Great job! You've advanced to level $newLevel."),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _loadNewQuestionSet();
                  },
                  child: const Text("Continue"),
                ),
              ],
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showIntro) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Jumbled Spelling'),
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
                  'Unscramble the letters to spell the word!\n\nDrag letters into boxes in the correct order.',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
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

    final task = levelWords[currentIndex];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Jumbled Spelling ($currentLevel)'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Drag the letters to form the correct word!',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                task.prompt,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: List.generate(placedLetters.length, (index) {
                  return DragTarget<String>(
                    onAcceptWithDetails:
                        (details) =>
                            setState(() => placedLetters[index] = details.data),
                    builder:
                        (context, _, __) => Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                placedLetters[index].isEmpty
                                    ? Colors.grey[200]
                                    : Colors.teal[100],
                            border: Border.all(color: Colors.black),
                          ),
                          child: Text(
                            placedLetters[index],
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children:
                    shuffledLetters.map((letter) {
                      return Draggable<String>(
                        data: letter,
                        feedback: Material(
                          color: Colors.transparent,
                          child: _letterTile(letter),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.4,
                          child: _letterTile(letter),
                        ),
                        child: _letterTile(letter),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 24),
              if (!showFeedback)
                ElevatedButton(
                  onPressed: _checkAnswer,
                  child: const Text('Check'),
                ),
              if (showFeedback) ...[
                AnimatedBuilder(
                  animation: _starController,
                  builder:
                      (context, child) => Transform.scale(
                        scale: 1.0 + (_starController.value * 0.5),
                        child: Icon(
                          correct ? Icons.star : Icons.cancel,
                          color: correct ? Colors.yellow : Colors.red,
                          size: 48,
                        ),
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  correct ? 'Great job!' : 'Oops! Try again or retry.',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                if (!correct)
                  ElevatedButton(onPressed: _retry, child: const Text('Retry')),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _nextQuestion,
                  child: const Text('Next'),
                ),
              ],
              const SizedBox(height: 20),
              Text('Correct in a row: $correctInARow'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _letterTile(String letter) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.teal.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        letter,
        style: const TextStyle(fontSize: 20, color: Colors.white),
      ),
    );
  }
}
