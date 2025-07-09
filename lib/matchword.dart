import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'core/local/user_session.dart';
import 'data/model/cefr_data.dart';

class MatchTheWordPage extends StatefulWidget {
  const MatchTheWordPage({super.key});

  @override
  State<MatchTheWordPage> createState() => _MatchTheWordPageState();
}

class _MatchTheWordPageState extends State<MatchTheWordPage>
    with SingleTickerProviderStateMixin {
  final FlutterTts tts = FlutterTts();
  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  int correctInARow = 0;
  int score = 0;
  List<MatchWordItem> currentPool = [];
  int currentIndex = 0;
  bool showIntro = true;
  bool showFeedback = false;
  bool correct = false;
  late AnimationController _starController;

  @override
  void initState() {
    super.initState();
    currentLevel = UserSession.cefrLevel;
    _loadQuestions();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _loadQuestions() {
    final pool = matchWordItems.where((q) => q.level == currentLevel).toList();
    pool.shuffle();
    setState(() {
      currentPool = pool.take(10).toList();
      currentIndex = 0;
      showFeedback = false;
    });
  }

  void _speak(String word) async {
    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.4);
    await tts.speak(word);
  }

  void _checkAnswer(String selected) {
    final current = currentPool[currentIndex];
    final isCorrect = selected == current.answer;
    setState(() {
      showFeedback = true;
      correct = isCorrect;
    });

    if (isCorrect) {
      correctInARow++;
      score++;
      _starController.forward(from: 0);
      if (correctInARow >= 10) {
        _levelUp();
        return;
      }
    } else {
      correctInARow = 0;
    }
  }

  void _nextQuestion() {
    if (currentIndex < currentPool.length - 1) {
      setState(() {
        currentIndex++;
        showFeedback = false;
      });
    } else {
      _loadQuestions();
    }
  }

  void _levelUp() {
    final idx = levels.indexOf(currentLevel);
    if (idx < levels.length - 1) {
      final newLevel = levels[idx + 1];
      setState(() {
        currentLevel = newLevel;
        correctInARow = 0;
        _loadQuestions();
      });

      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("🎉 Level Up!"),
              content: Text("Great job! You've advanced to level $newLevel."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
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
        appBar: AppBar(
          title: const Text('Match the Word'),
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
                  'Listen to the word and choose the correct spelling from the options!',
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

    final q = currentPool[currentIndex];
    final shuffled = [...q.options];
    if (!shuffled.contains(q.answer)) shuffled.add(q.answer);
    shuffled.shuffle();

    return Scaffold(
      appBar: AppBar(
        title: Text('Match the Word - $currentLevel'),
        backgroundColor: const Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Tap the speaker to hear the word. Then choose the correct spelling!',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              IconButton(
                icon: const Icon(Icons.volume_up, size: 40),
                onPressed: () => _speak(q.answer),
              ),
              const SizedBox(height: 16),

              if (!showFeedback)
                ...shuffled.map(
                  (opt) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ElevatedButton(
                      onPressed: () => _checkAnswer(opt),
                      child: Text(opt, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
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
                  textAlign: TextAlign.center,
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
                            }),
                        child: const Text('Retry'),
                      ),
                    if (!correct) const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 30),
              Text(
                'Score: $score | Correct in a row: $correctInARow',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
