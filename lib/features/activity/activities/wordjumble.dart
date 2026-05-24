import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:lottie/lottie.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';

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
  List<String> _usedWords = [];
  String feedback = '';
  bool isCorrect = false;
  int score = 0;
  int streak = 0;
  bool showIntro = true;
  bool showLevelUp = false;
  bool showConfetti = false;
  Timer? _timer;
  int _timeLeft = 30;
  int totalAttempts = 0;
  bool _hasSubmitted = false;
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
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
          feedback = "Time's up!";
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
      _usedWords.clear();
      feedback = '';
      isCorrect = false;
      _hasSubmitted = false;
      showIntro = false;
    });
    startTimer();
  }

  void checkAnswer() {
    _timer?.cancel();
    bool correct = listEquals(selectedWords, originalOrder);
    totalAttempts++;

    setState(() {
      isCorrect = correct;
      _hasSubmitted = true;
      feedback = correct ? 'Great job! You got it right!' : 'Try again!';
      if (correct) {
        score++;
        streak++;
        _iconController.forward(from: 0);
        if (streak >= 10) {
          showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              showConfetti = false;
              showLevelUp = true;
            });
          });
        }
      } else {
        streak = 0;
        _iconController.forward(from: 0);
      }
    });
  }

  void upgradeLevel() {
    _timer?.cancel();
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    int currentIndex = levels.indexOf(currentLevel);

    if (currentIndex < levels.length - 1) {
      setState(() async {
        await logActivityProgress(
          activity: 'Word Jumble',
          category: 'Grammar',
          wpm: 0,
          correct: score,
          total: totalAttempts,
          level: currentLevel,
        );
        final result = ActivityResult(
          activityName: 'Word Jumble',
          category: SkillCategory.Grammar,
          pointsScored: score,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);

        if (UserProgressManager().canLevelUpCEFR()) {
          final nextCefr = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextCefr);
        }
        currentLevel = levels[currentIndex + 1];
        await UserSession.setCefrLevel(currentLevel);

        score = 0;
        streak = 0;
        totalAttempts = 0;
        showLevelUp = false;
        showIntro = true;
      });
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
              colors: [Color(0xFFEDE9FE), Color(0xFFFFF0FB)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.swap_horiz_rounded, color: AppColors.purple, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Word Jumble', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Drag and drop the words to build the correct sentence!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.shuffle_rounded,       AppColors.purple, 'Jumbled words',  'The words appear in random order.'),
        _stepCard(Icons.drag_indicator_rounded, AppColors.teal,   'Drag to arrange','Drop words into the slots to form a sentence.'),
        _stepCard(Icons.timer_rounded,          AppColors.gold,   '30 seconds',    'Race the clock — you have 30 seconds!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.purple, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(currentLevel, style: AppText.head(20, color: AppColors.purple)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start Activity',
          icon: Icons.play_arrow_rounded,
          color: AppColors.purple,
          onTap: loadNewTask,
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
          Text('Sentence master! 🌟', style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFEDE9FE), Color(0xFFFFF0FB)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(currentLevel, style: AppText.head(52, color: AppColors.purple)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.purple, onTap: upgradeLevel),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final availableWords = currentWords.where((w) => !_usedWords.contains(w)).toList();

    // Timer color
    final timerColor = _timeLeft > 10 ? AppColors.teal : AppColors.error;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        // Stats + timer row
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
              Text('$streak 🔥', style: AppText.head(13, color: AppColors.pink)),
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
            decoration: BoxDecoration(
              color: timerColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: timerColor.withOpacity(0.3), width: 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.timer_rounded, size: 15, color: timerColor),
              const SizedBox(width: 5),
              Text('$_timeLeft s', style: AppText.head(13, color: timerColor)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        // Word bank card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: AppShadows.card,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppPill('Word Bank', bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.shuffle_rounded),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8, runSpacing: 8,
              alignment: WrapAlignment.center,
              children: availableWords.map((word) {
                return Draggable<String>(
                  data: word,
                  feedback: Material(
                    color: Colors.transparent,
                    child: _wordChip(word, dragging: false),
                  ),
                  childWhenDragging: Opacity(opacity: 0.3, child: _wordChip(word, dragging: false)),
                  child: _wordChip(word, dragging: false),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            AppPill('Your Sentence', bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.drag_indicator_rounded),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(originalOrder.length, (index) {
                final word = index < selectedWords.length ? selectedWords[index] : '';
                return DragTarget<String>(
                  builder: (context, candidateData, rejectedData) {
                    final isHovered = candidateData.isNotEmpty;
                    return GestureDetector(
                      onTap: () {
                        if (word.isNotEmpty) {
                          setState(() {
                            _usedWords.remove(word);
                            selectedWords.removeAt(index);
                          });
                        }
                      },
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 70),
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: word.isNotEmpty
                              ? AppColors.tealLight
                              : (isHovered ? AppColors.purpleLight : AppColors.surface),
                          border: Border.all(
                            color: word.isNotEmpty ? AppColors.teal : (isHovered ? AppColors.purple : AppColors.border),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        alignment: Alignment.center,
                        child: Text(word, style: AppText.head(14, color: word.isNotEmpty ? AppColors.teal : AppColors.inkMuted)),
                      ),
                    );
                  },
                  onAcceptWithDetails: (details) {
                    if (selectedWords.length < originalOrder.length) {
                      setState(() {
                        selectedWords.add(details.data);
                        _usedWords.add(details.data);
                      });
                    }
                  },
                );
              }),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        if (feedback.isNotEmpty) ...[
          AnimatedBuilder(
            animation: _iconController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_iconController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: isCorrect ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: (isCorrect ? AppColors.success : AppColors.error).withOpacity(0.28), width: 1.2),
                ),
                child: Row(children: [
                  Icon(isCorrect ? Icons.star_rounded : Icons.refresh_rounded,
                      color: isCorrect ? AppColors.success : AppColors.error, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text(feedback, style: AppText.head(14, color: isCorrect ? AppColors.success : AppColors.error))),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        AppPrimaryBtn(
          label: _hasSubmitted ? 'Next' : 'Submit',
          icon: _hasSubmitted ? Icons.arrow_forward_rounded : Icons.check_rounded,
          color: AppColors.purple,
          onTap: _hasSubmitted ? loadNewTask : checkAnswer,
        ),
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _wordChip(String word, {required bool dragging}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        border: Border.all(color: AppColors.purple.withOpacity(0.4), width: 1.5),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: AppShadows.soft,
      ),
      child: Text(word, style: AppText.head(14, color: AppColors.purple)),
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
    if (showLevelUp) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Word Jumble',
        subtitle: showIntro ? null : 'Level $currentLevel',
        actions: showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(currentLevel, bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
