import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'dart:math';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';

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
  int totalCorrect = 0;
  int totalAttempts = 0;
  late SpellingTask currentTask;
  String userInput = '';
  bool showFeedback = false;
  bool correct = false;
  bool showIntro = true;
  bool showConfetti = false;
  bool showLevelUpScreen = false;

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
    inputEnabled = true;
  }

  void _submitAnswer() async {
    final isCorrect =
        userInput.trim().toLowerCase() == currentTask.answer.toLowerCase();

    totalAttempts++;

    setState(() {
      showFeedback = true;
      correct = isCorrect;
      _textController.clear();
      inputEnabled = false;
    });

    if (isCorrect) {
      correctStreak++;
      totalCorrect++;
      _starController.forward(from: 0);

      if (correctStreak >= 10) {
        await logActivityProgress(
          activity: 'Fill in the Blanks',
          category: 'Spelling',
          wpm: 0,
          correct: totalCorrect,
          total: totalAttempts,
          level: currentLevel,
        );
        final result = ActivityResult(
          activityName: 'Fill in the Blanks',
          category: SkillCategory.Spelling,
          pointsScored: totalCorrect,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);

        if (UserProgressManager().canLevelUpCEFR()) {
          final nextLevel = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextLevel);
        }

        final nextIndex = levels.indexOf(currentLevel) + 1;
        if (nextIndex < levels.length) {
          setState(() {
            showConfetti = true;
          });

          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              showConfetti = false;
              showLevelUpScreen = true;
              currentLevel = levels[nextIndex];
                UserSession.setCefrLevel(currentLevel);
              correctStreak = 0;
              totalCorrect = 0;
              totalAttempts = 0;
            });
          });
        }
      }
    } else {
      correctStreak = 0;
    }
  }

  void _continueAfterLevelUp() {
    setState(() {
      showLevelUpScreen = false;
      _loadNextTask();
    });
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
              colors: [Color(0xFFFFF0FB), Color(0xFFEDE9FE)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.edit_rounded, color: AppColors.pink, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Fill in the Blanks', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Read the clue and type the correct spelling!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.lightbulb_rounded,  AppColors.gold,   'Read the clue',  'Look at the hint and think of the word.'),
        _stepCard(Icons.spellcheck_rounded,  AppColors.pink,   'Type carefully', 'Enter the correct spelling in the box.'),
        _stepCard(Icons.stars_rounded,       AppColors.purple, 'Level up',       'Get 10 correct in a row to advance!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.pinkLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.pink, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(currentLevel, style: AppText.head(20, color: AppColors.pink)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: "Let's Start!",
          icon: Icons.play_arrow_rounded,
          color: AppColors.pink,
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
          Text('Spelling superstar! 🌟', style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFF0FB), Color(0xFFEDE9FE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(currentLevel, style: AppText.head(52, color: AppColors.pink)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.pink, onTap: _continueAfterLevelUp),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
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
              Text('$correctStreak 🔥', style: AppText.head(13, color: AppColors.pink)),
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
              Text('$totalCorrect', style: AppText.head(13, color: AppColors.success)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        // Clue card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: AppShadows.card,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppPill('Clue', bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.lightbulb_rounded),
            const SizedBox(height: 16),
            Text(currentTask.prompt, style: AppText.passage(18), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            _buildBlankBoxes(currentTask.answer),
          ]),
        ),
        const SizedBox(height: 20),
        // Text input
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: AppShadows.soft,
          ),
          child: TextField(
            controller: _textController,
            enabled: inputEnabled,
            onChanged: (val) => setState(() => userInput = val),
            textAlign: TextAlign.center,
            style: AppText.head(18),
            decoration: InputDecoration(
              hintText: 'Type your answer here…',
              hintStyle: AppText.body(16, color: AppColors.inkMuted),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!showFeedback)
          AppPrimaryBtn(
            label: 'Check Answer',
            icon: Icons.check_rounded,
            color: AppColors.pink,
            onTap: _submitAnswer,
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
                  Expanded(child: Text(
                    correct ? 'Great spelling! 🌟' : 'Oops! Try the next one.',
                    style: AppText.head(14, color: correct ? AppColors.success : AppColors.error),
                  )),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (!correct) ...[
              Expanded(child: AppOutlineBtn(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                color: AppColors.error,
                onTap: () => setState(() {
                  showFeedback = false;
                  userInput = '';
                  inputEnabled = true;
                }),
              )),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppPrimaryBtn(
              label: 'Next',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.pink,
              onTap: () => setState(() {
                _loadNextTask();
                inputEnabled = true;
                showFeedback = false;
              }),
            )),
          ]),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _buildBlankBoxes(String answer) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(answer.length, (index) {
        final filled = index < userInput.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 34,
          height: 42,
          decoration: BoxDecoration(
            color: filled ? AppColors.pinkLight : AppColors.surface,
            border: Border.all(
              color: filled ? AppColors.pink : AppColors.border,
              width: filled ? 2 : 1.5,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xs),
            boxShadow: filled ? AppShadows.soft : null,
          ),
          alignment: Alignment.center,
          child: Text(
            filled ? userInput[index].toUpperCase() : '',
            style: AppText.head(18, color: AppColors.pink),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showConfetti) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(child: Lottie.asset('assets/confetti.json', repeat: false, width: 300, height: 300)),
      );
    }
    if (showLevelUpScreen) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Fill in the Blanks',
        subtitle: showIntro ? null : 'Level $currentLevel',
        actions: showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(currentLevel, bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
