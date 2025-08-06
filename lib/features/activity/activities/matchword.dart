import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/local/progresslogger.dart';

class MatchTheWordPage extends StatefulWidget {
  const MatchTheWordPage({super.key});

  @override
  State<MatchTheWordPage> createState() => _MatchTheWordPageState();
}

class _MatchTheWordPageState extends State<MatchTheWordPage> {
  final FlutterTts tts = FlutterTts();
  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  late String currentLevel;
  int correctInARow = 0;
  int score = 0;
  int totalAttempts = 0;
  List<MatchWordItem> currentPool = [];
  int currentIndex = 0;
  bool showIntro = true;
  bool showFeedback = false;
  bool correct = false;

  @override
  void initState() {
    super.initState();
    currentLevel = UserSession.cefrLevel;
    _loadQuestions();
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
    await tts.setLanguage('en-IN');
    await tts.setSpeechRate(0.4);
    await tts.speak(word);
  }

  void _checkAnswer(String selected) {
     totalAttempts++; // ✅ track each attempt
    final current = currentPool[currentIndex];
    final isCorrect = selected == current.answer;

    setState(() {
      showFeedback = true;
      correct = isCorrect;
      if (isCorrect) {
        correctInARow++;
        score++;
        // 🔥 Log progress
        UserProgressManager().addResult(
          ActivityResult(
            activityName: 'Match the Word',
            category: SkillCategory.Spelling,
            pointsScored: 1,
            totalPoints: 1,
          ),
        );
        if (correctInARow >= 10) {
          _levelUp();
          return;
        }
      } else {
        correctInARow = 0;
        // 🔥 Log wrong attempt
        UserProgressManager().addResult(
          ActivityResult(
            activityName: 'Match the Word',
            category: SkillCategory.Spelling,
            pointsScored: 0,
            totalPoints: 1,
          ),
        );
      }
    });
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

  void _levelUp() async {
    final idx = levels.indexOf(currentLevel);
    if (idx < levels.length - 1) {
      final newLevel = levels[idx + 1];
         
          // ✅ Firestore logging
    await logActivityProgress(
      activity: 'Match the Word',
      category: 'Spelling',
      wpm: 0,
      correct: score,
      total: totalAttempts,
      level: currentLevel,
    );
    final result = ActivityResult(
      activityName: 'Match the Word',
      category: SkillCategory.Spelling,
      pointsScored: score,
      totalPoints: totalAttempts,
    );
   await UserProgressManager().addResult(result);
   
    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
      setState(() async {
        currentLevel = newLevel;
        await UserSession.setCefrLevel(newLevel);
        correctInARow = 0;
        _loadQuestions();
      });

      showDialog(
        context: context,
        builder:
            (context) => Scaffold(
              backgroundColor: const Color(0xFFA0E7E5),
              appBar: AppBar(
                title: Text(
                  "Level Up! ($newLevel)",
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

  @override
  Widget build(BuildContext context) {
    if (showIntro) {
      return Scaffold(
        backgroundColor: const Color(0xFFA0E7E5),
        appBar: AppBar(
          title: Text(
            'Match the Word ($currentLevel)',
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
                  'Listen to the word and choose the correct spelling from the options!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => setState(() => showIntro = false),
                  child: const Text('Start Activity'),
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
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Match the Word ($currentLevel)',
          style: GoogleFonts.leagueSpartan(),
        ),
        backgroundColor: const Color(0xFFC77DFF),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                  Icon(
                    correct ? Icons.star : Icons.cancel,
                    color: correct ? Colors.yellow : Colors.red,
                    size: 48,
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
                  'Score: $score | Streak: $correctInARow',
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
