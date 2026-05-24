import 'package:flutter/material.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';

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
  int score = 0;
  int currentIndex = 0;
  int totalAttempts = 0;
  List<String> shuffledLetters = [];
  List<String?> placedLetters = [];
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  bool showLevelUp = false;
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
    score = 0;
    _loadCurrentWord();
  }

  void _loadCurrentWord() {
    final word = levelWords[currentIndex].answer;
    shuffledLetters = word.split('')..shuffle();
    placedLetters = List.filled(word.length, null);
    showFeedback = false;
    correct = false;
  }

  void _checkAnswer() {
    totalAttempts++;
    final answer = levelWords[currentIndex].answer;
    final userInput = placedLetters.map((e) => e ?? '').join();
    final isCorrect = userInput == answer;

    setState(() {
      showFeedback = true;
      correct = isCorrect;
    });

    if (isCorrect) {
      correctInARow++;
      score++;
      _starController.forward(from: 0);
      if (correctInARow >= 10) showLevelUp = true;
    } else {
      correctInARow = 0;
    }
  }

  void _retry() {
    setState(() {
      placedLetters = List.filled(placedLetters.length, null);
      showFeedback = false;
    });
  }

  void _nextQuestion() {
    setState(() {
      if (currentIndex < levelWords.length - 1) {
        currentIndex++;
        _loadCurrentWord();
      } else {
        _loadNewQuestionSet();
      }
    });
  }

  void _handleLevelUp() async {
    final idx = cefrLevels.indexOf(currentLevel);
    if (idx < cefrLevels.length - 1) {
      await logActivityProgress(
        activity: 'Jumbled Spelling',
        category: 'Spelling',
        wpm: 0,
        correct: score,
        total: totalAttempts,
        level: currentLevel,
      );
      final result = ActivityResult(
        activityName: 'Jumbled Spelling',
        category: SkillCategory.Spelling,
        pointsScored: score,
        totalPoints: totalAttempts,
      );
      await UserProgressManager().addResult(result);

      if (UserProgressManager().canLevelUpCEFR()) {
        final nextCefr = UserSession.getNextCefrLevel();
        await UserSession.setCefrLevel(nextCefr);
      }
      final newLevel = cefrLevels[idx + 1];
      setState(() {
        currentLevel = newLevel;
        correctInARow = 0;
        score = 0;
        totalAttempts = 0;
        showLevelUp = false;
      });

      await UserSession.setCefrLevel(newLevel);
      _loadNewQuestionSet();
    }
  }

  Widget _introScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFCCF5F2), Color(0xFFFFF0FB)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.abc_rounded, color: AppColors.teal, size: 40),
            ),
            const SizedBox(height: 18),
            Text('Jumbled Spelling', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Unscramble the letters to spell the word correctly!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.lightbulb_rounded,      AppColors.gold,   'Read the clue',    'See the hint for the word you need to spell.'),
        _stepCard(Icons.drag_indicator_rounded,  AppColors.teal,   'Drag letters',     'Place the scrambled letters in the correct order.'),
        _stepCard(Icons.stars_rounded,           AppColors.purple, 'Level up',         'Get 10 correct in a row to advance!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.teal, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(currentLevel, style: AppText.head(20, color: AppColors.teal)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start',
          icon: Icons.play_arrow_rounded,
          color: AppColors.teal,
          onTap: () => setState(() => showIntro = false),
        ),
        const SizedBox(height: 28),
      ]),
    );
  }

  Widget _stepCard(IconData icon, Color color, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md), boxShadow: AppShadows.soft),
        child: Row(children: [
          AppIconBox(icon, color: color, size: 22, padding: 11),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.head(14)),
            const SizedBox(height: 3),
            Text(desc, style: AppText.body(13, color: AppColors.inkSub)),
          ])),
        ]),
      ),
    );
  }

  Widget _levelUpScreen() => Scaffold(
    backgroundColor: AppColors.pageBg,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFF59E0B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
              boxShadow: AppShadows.glow(AppColors.gold),
            ),
            child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 58),
          ),
          const SizedBox(height: 32),
          Text('Level Up!', style: AppText.head(36)),
          const SizedBox(height: 10),
          Text('Word wizard! 🌟', style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFCCF5F2), Color(0xFFFFF0FB)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(currentLevel, style: AppText.head(52, color: AppColors.teal)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.teal, onTap: _handleLevelUp),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final task = levelWords[currentIndex];
    final placedSet = placedLetters.whereType<String>().toList();
    final remainingLetters = [...shuffledLetters];
    for (var l in placedSet) {
      remainingLetters.remove(l);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        // Stats row
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.pink.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.pink.withOpacity(0.22), width: 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.local_fire_department_rounded, size: 17, color: AppColors.pink),
              const SizedBox(width: 6),
              Text('$correctInARow 🔥', style: AppText.head(13, color: AppColors.pink)),
            ]),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.success.withOpacity(0.22), width: 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_outline_rounded, size: 17, color: AppColors.success),
              const SizedBox(width: 6),
              Text('$score', style: AppText.head(13, color: AppColors.success)),
            ]),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.full), boxShadow: AppShadows.soft),
            child: Text('${currentIndex + 1}/${levelWords.length}', style: AppText.body(13, color: AppColors.inkSub)),
          ),
        ]),
        const SizedBox(height: 18),
        // Main card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            AppPill('Unscramble', bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.abc_rounded),
            const SizedBox(height: 14),
            Text(task.prompt, style: AppText.passage(17), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            // Answer slots
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(placedLetters.length, (index) {
                return DragTarget<String>(
                  onAcceptWithDetails: (details) {
                    setState(() => placedLetters[index] = details.data);
                  },
                  builder: (context, _, __) {
                    return GestureDetector(
                      onTap: () => setState(() => placedLetters[index] = null),
                      child: Container(
                        width: 42,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: placedLetters[index] != null ? AppColors.tealLight : AppColors.surface,
                          border: Border.all(
                            color: placedLetters[index] != null ? AppColors.teal : AppColors.border,
                            width: placedLetters[index] != null ? 2 : 1.5,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          placedLetters[index] ?? '',
                          style: AppText.head(20, color: AppColors.teal),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            // Remaining letter tiles
            Wrap(
              spacing: 8, runSpacing: 8,
              alignment: WrapAlignment.center,
              children: remainingLetters.map((letter) {
                return Draggable<String>(
                  data: letter,
                  feedback: Material(color: Colors.transparent, child: _letterTile(letter)),
                  childWhenDragging: Opacity(opacity: 0.4, child: _letterTile(letter)),
                  child: _letterTile(letter),
                );
              }).toList(),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        if (!showFeedback)
          AppPrimaryBtn(
            label: 'Check',
            icon: Icons.check_rounded,
            color: AppColors.teal,
            onTap: _checkAnswer,
          ),
        if (showFeedback) ...[
          AnimatedBuilder(
            animation: _starController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_starController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: correct ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: (correct ? AppColors.success : AppColors.error).withOpacity(0.28), width: 1.2),
                ),
                child: Row(children: [
                  Icon(correct ? Icons.star_rounded : Icons.refresh_rounded,
                      color: correct ? AppColors.success : AppColors.error, size: 28),
                  const SizedBox(width: 12),
                  Text(correct ? 'Great job! 🌟' : 'Oops! Try again.',
                      style: AppText.head(14, color: correct ? AppColors.success : AppColors.error)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (!correct) ...[
              Expanded(child: AppOutlineBtn(label: 'Retry', icon: Icons.refresh_rounded, color: AppColors.error, onTap: _retry)),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppPrimaryBtn(label: 'Next', icon: Icons.arrow_forward_rounded, color: AppColors.teal, onTap: _nextQuestion)),
          ]),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _letterTile(String letter) {
    return Container(
      width: 42,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.teal, AppColors.teal.withOpacity(0.8)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        boxShadow: AppShadows.soft,
      ),
      child: Text(letter, style: AppText.head(20, color: Colors.white)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showLevelUp) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Jumbled Spelling',
        subtitle: showIntro ? null : 'Level $currentLevel',
        actions: showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(currentLevel, bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
