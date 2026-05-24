import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';
import 'dart:math' as math;
import '../../../core/theme/ds.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class FlashcardExplorer extends StatefulWidget {
  const FlashcardExplorer({super.key});

  @override
  State<FlashcardExplorer> createState() => _FlashcardExplorerState();
}

class _FlashcardExplorerState extends State<FlashcardExplorer>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  String currentLevel = UserSession.cefrLevel;

  bool inQuizMode = false;
  int quizIndex = 0;
  int correctAnswers = 0;
  int streak = 0;
  int totalAttempts = 0;
  bool showIntro = true;
  bool showLevelUp = false;
  bool showBack = false;
  bool showFeedback = false;
  bool lastAnswerCorrect = false;

  List<Map<String, dynamic>> quizQuestions = [];
  List<Flashcard> currentCards = [];
  List<String> levelOrder = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  final FlutterTts tts = FlutterTts();

  late AnimationController _flipController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_flipController);
    _loadFlashcards();
  }

  void _loadFlashcards() {
    currentCards =
        flashcards.where((f) => f.level == currentLevel).toList()..shuffle();
    currentIndex = 0;
    inQuizMode = false;
    correctAnswers = 0;
    streak = 0;
    showBack = false;
  }

  void _speak(String text) async {
    await tts.setLanguage("en-IN");
    await tts.setPitch(1.0);
    await tts.speak(text);
  }

  void _nextCard() {
    setState(() {
      showBack = false;
      _flipController.reset();
      if (currentIndex + 1 >= currentCards.length) {
        _startQuiz();
      } else {
        currentIndex++;
      }
    });
  }

  void _previousCard() {
    setState(() {
      showBack = false;
      _flipController.reset();
      if (currentIndex > 0) currentIndex--;
    });
  }

  void _startQuiz() {
    final allOptions = flashcards.map((f) => f.definition).toSet().toList();
    final random = Random();
    quizQuestions = currentCards.map((card) {
      final options = <String>{card.definition};
      while (options.length < 4) {
        final candidate = allOptions[random.nextInt(allOptions.length)];
        options.add(candidate);
      }
      final shuffledOptions = options.toList()..shuffle();
      return {
        'word': card.word,
        'correct': card.definition,
        'options': shuffledOptions,
      };
    }).toList();
    quizQuestions.shuffle();
    quizIndex = 0;
    correctAnswers = 0;
    streak = 0;
    showFeedback = false;
    setState(() => inQuizMode = true);
  }

  void _answerQuiz(String selected) {
    final correct = quizQuestions[quizIndex]['correct'];
    final isCorrect = selected == correct;
    totalAttempts++;
    setState(() {
      lastAnswerCorrect = isCorrect;
      showFeedback = true;
      if (isCorrect) {
        correctAnswers++;
        streak++;
        if (streak >= 5) {
          showLevelUp = true;
        } else {
          Future.delayed(const Duration(seconds: 2), () {
            setState(() {
              quizIndex++;
              showFeedback = false;
            });
          });
        }
      } else {
        streak = 0;
      }
    });
  }

  void _retryQuiz() => setState(() => showFeedback = false);

  void _nextQuizQuestion() => setState(() {
        quizIndex++;
        showFeedback = false;
      });

  void _levelUp() {
    int idx = levelOrder.indexOf(currentLevel);
    if (idx < levelOrder.length - 1) {
      final nextLevel = levelOrder[idx + 1];
      setState(() async {
        await logActivityProgress(
          activity: 'Flashcard Explorer',
          category: 'Vocabulary',
          correct: correctAnswers,
          total: totalAttempts,
          level: currentLevel,
          wpm: 0,
        );
        final result = ActivityResult(
          activityName: 'Flashcard Explorer',
          category: SkillCategory.Vocabulary,
          pointsScored: correctAnswers,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);
        if (UserProgressManager().canLevelUpCEFR()) {
          final nextCefr = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextCefr);
        }
        currentLevel = nextLevel;
        await UserSession.setCefrLevel(currentLevel);
        totalAttempts = 0;
        correctAnswers = 0;
        streak = 0;
        showLevelUp = false;
        _loadFlashcards();
      });
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  // ── Shared intro screen ──────────────────────────────────────────────────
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
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.style_rounded, color: AppColors.pink, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Flashcard Explorer', style: AppText.head(24)),
            const SizedBox(height: 8),
            Text(
              'Flip cards to learn new words, then test yourself in quiz mode!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        Text('How it works', style: AppText.head(17)),
        const SizedBox(height: 14),
        _stepCard(Icons.style_rounded,      AppColors.pink,   'Flip the card',  'Tap a flashcard to reveal its definition and example.'),
        _stepCard(Icons.volume_up_rounded,  AppColors.teal,   'Hear it',        'Tap the speaker button to hear the word pronounced.'),
        _stepCard(Icons.quiz_rounded,       AppColors.purple, 'Take the quiz',  'After all cards, test your knowledge with a quick quiz!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.pinkLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.pink, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your current level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(currentLevel, style: AppText.head(20, color: AppColors.pink)),
            ]),
            const Spacer(),
            Text('${currentCards.length} cards', style: AppText.body(13, color: AppColors.inkMuted)),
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
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.soft,
        ),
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

  // ── Level-up screen ────────────────────────────────────────────────────────
  Widget _levelUpScreen() => Scaffold(
    backgroundColor: AppColors.pageBg,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: AppShadows.glow(AppColors.gold),
            ),
            child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 58),
          ),
          const SizedBox(height: 32),
          Text('Level Up!', style: AppText.head(36)),
          const SizedBox(height: 10),
          Text("You're amazing! Keep exploring! 🌟",
              style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEDE9FE), Color(0xFFFFF0FB)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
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
          AppPrimaryBtn(
            label: 'Keep Going!',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.pink,
            onTap: _levelUp,
          ),
        ]),
      ),
    ),
  );

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _statsRow() => Row(children: [
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.gold.withOpacity(0.22), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_fire_department_rounded, size: 17, color: AppColors.gold),
        const SizedBox(width: 7),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('$streak 🔥', style: AppText.head(14, color: AppColors.gold)),
          Text('Streak', style: AppText.body(10, color: AppColors.gold.withOpacity(0.75))),
        ]),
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
        const SizedBox(width: 7),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('$correctAnswers', style: AppText.head(14, color: AppColors.success)),
          Text('Correct', style: AppText.body(10, color: AppColors.success.withOpacity(0.75))),
        ]),
      ]),
    ),
    const Spacer(),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: AppShadows.soft,
      ),
      child: Text(
        inQuizMode ? 'Q ${quizIndex + 1}/${quizQuestions.length}' : '${currentIndex + 1}/${currentCards.length}',
        style: AppText.body(13, color: AppColors.inkSub),
      ),
    ),
  ]);

  // ── Flashcard UI ────────────────────────────────────────────────────────────
  Widget _buildFlashcardUI() {
    final card = currentCards[currentIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        _statsRow(),
        const SizedBox(height: 18),
        // Flip card
        GestureDetector(
          onTap: () {
            if (_flipController.isAnimating) return;
            if (showBack) {
              _flipController.reverse();
            } else {
              _flipController.forward();
            }
            setState(() => showBack = !showBack);
          },
          child: AnimatedBuilder(
            animation: _flipController,
            builder: (context, child) {
              final isBackVisible = _flipController.value >= 0.5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(math.pi * _flipController.value),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 200),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isBackVisible
                          ? [AppColors.tealLight, const Color(0xFFE0FDF4)]
                          : [AppColors.pinkLight, const Color(0xFFFFF0FB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadows.card,
                    border: Border.all(
                      color: isBackVisible
                          ? AppColors.teal.withOpacity(0.18)
                          : AppColors.pink.withOpacity(0.18),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: isBackVisible
                        ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(math.pi),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              AppPill('Definition', bg: AppColors.tealLight, fg: AppColors.teal),
                              const SizedBox(height: 14),
                              Text(card.definition,
                                  style: AppText.body(17, color: AppColors.ink),
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              Text('e.g. ${card.example}',
                                  style: AppText.body(14, color: AppColors.inkSub, height: 1.5),
                                  textAlign: TextAlign.center),
                            ]),
                          )
                        : Column(mainAxisSize: MainAxisSize.min, children: [
                            AppPill('Tap to flip', bg: AppColors.pinkLight, fg: AppColors.pink,
                                icon: Icons.touch_app_rounded),
                            const SizedBox(height: 18),
                            Text(card.word,
                                style: AppText.head(32, color: AppColors.ink),
                                textAlign: TextAlign.center),
                          ]),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        // Hear button
        OutlinedButton.icon(
          onPressed: () => _speak('${card.word}. ${card.definition}. ${card.example}'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teal,
            side: const BorderSide(color: AppColors.teal, width: 1.4),
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
          icon: const Icon(Icons.volume_up_rounded, size: 18),
          label: Text('Hear the word', style: AppText.head(14, color: AppColors.teal)),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: AppOutlineBtn(
              label: 'Previous',
              icon: Icons.arrow_back_rounded,
              color: AppColors.inkSub,
              onTap: _previousCard,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppPrimaryBtn(
              label: 'Next',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.pink,
              onTap: _nextCard,
            ),
          ),
        ]),
        const SizedBox(height: 32),
      ]),
    );
  }

  // ── Quiz UI ─────────────────────────────────────────────────────────────────
  Widget _buildQuizUI() {
    final question = quizQuestions[quizIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        _statsRow(),
        const SizedBox(height: 18),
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
            Row(children: [
              AppPill('Quiz Mode', bg: AppColors.purpleLight, fg: AppColors.purple,
                  icon: Icons.quiz_rounded),
            ]),
            const SizedBox(height: 18),
            Text('What is the meaning of…', style: AppText.body(14, color: AppColors.inkSub)),
            const SizedBox(height: 8),
            Text('"${question['word']}"',
                style: AppText.head(26, color: AppColors.purple),
                textAlign: TextAlign.center),
          ]),
        ),
        const SizedBox(height: 20),
        if (!showFeedback)
          ...(question['options'] as List<dynamic>).map<Widget>((opt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppPrimaryBtn(
                label: opt as String,
                color: AppColors.purple,
                onTap: () => _answerQuiz(opt),
              ),
            );
          }),
        if (showFeedback) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            decoration: BoxDecoration(
              color: lastAnswerCorrect ? AppColors.successLight : AppColors.errorLight,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: (lastAnswerCorrect ? AppColors.success : AppColors.error).withOpacity(0.28),
                width: 1.2,
              ),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (lastAnswerCorrect ? AppColors.success : AppColors.error).withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  lastAnswerCorrect ? Icons.star_rounded : Icons.refresh_rounded,
                  color: lastAnswerCorrect ? AppColors.success : AppColors.error,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(
                lastAnswerCorrect ? 'Amazing! 🌟 Great job!' : 'Oops! Try again!',
                style: AppText.head(14,
                    color: lastAnswerCorrect ? AppColors.success : AppColors.error),
              )),
            ]),
          ),
          const SizedBox(height: 16),
          if (!lastAnswerCorrect) ...[
            AppOutlineBtn(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              color: AppColors.error,
              onTap: _retryQuiz,
            ),
            const SizedBox(height: 10),
          ],
          AppPrimaryBtn(
            label: 'Next Question',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.pink,
            onTap: _nextQuizQuestion,
          ),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showLevelUp) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Flashcard Explorer',
        subtitle: showIntro ? null : 'Level $currentLevel',
        actions: showIntro
            ? null
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: AppPill(currentLevel,
                      bg: AppColors.pinkLight,
                      fg: AppColors.pink,
                      icon: Icons.military_tech_outlined),
                ),
              ],
      ),
      body: showIntro
          ? _introScreen()
          : (inQuizMode ? _buildQuizUI() : _buildFlashcardUI()),
    );
  }
}
