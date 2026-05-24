import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/ds.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class TrueFalsePage extends StatefulWidget {
  const TrueFalsePage({super.key});

  @override
  State<TrueFalsePage> createState() => _TrueFalsePageState();
}

class _TrueFalsePageState extends State<TrueFalsePage>
    with SingleTickerProviderStateMixin {
  late List<TrueFalseItem> questions;
  int currentIndex = 0;
  int _score = 0;
  int _correctInARow = 0;
  String level = UserSession.cefrLevel;
  String feedback = '';
  bool showStatement = false;
  bool showIntro = true;
  bool hasAnswered = false;
  bool showLevelUpScreen = false;
  bool wasCorrect = false;
  bool showConfetti = false;
  bool heardSentence = false;
  bool hasHeardSentence = false;
  int totalAttempts = 0;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  late AnimationController _iconController;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _loadQuestions() {
    final all = trueFalseItems.where((q) => q.level == level).toList();
    all.shuffle();
    questions = all.take(10).toList();
    currentIndex = 0;
    _score = 0;
    _correctInARow = 0;
    feedback = '';
    showStatement = false;
    hasAnswered = false;
    heardSentence = false;
  }

  void _handleAnswer(bool userAnswer) {
    final correct = questions[currentIndex].isTrue == userAnswer;
    totalAttempts++;
    setState(() {
      hasAnswered = true;
      wasCorrect = correct;
      feedback = correct ? 'Correct! Great thinking!' : 'Not quite. Keep trying!';
      _iconController.forward(from: 0);
      if (correct) {
        _score++;
        _correctInARow++;
        if (_correctInARow == 10) {
          showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              showConfetti = false;
              showLevelUpScreen = true;
            });
          });
        }
      } else {
        _correctInARow = 0;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (currentIndex < questions.length - 1) {
        currentIndex++;
        feedback = '';
        showStatement = false;
        hasAnswered = false;
        heardSentence = false;
        hasHeardSentence = false;
      } else {
        _loadQuestions();
      }
    });
  }

  void _levelUp() {
    final idx = levels.indexOf(level);
    if (idx < levels.length - 1) {
      final nextLevel = levels[idx + 1];
      setState(() async {
        await logActivityProgress(
          activity: 'True or False',
          category: 'Comprehension',
          wpm: 0,
          correct: _score,
          total: totalAttempts,
          level: level,
        );
        final result = ActivityResult(
          activityName: 'True or False',
          category: SkillCategory.Comprehension,
          pointsScored: _score,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);
        if (UserProgressManager().canLevelUpCEFR()) {
          final nextCefr = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextCefr);
        }
        level = nextLevel;
        await UserSession.setCefrLevel(nextLevel);
        totalAttempts = 0;
        _loadQuestions();
        showLevelUpScreen = true;
      });
    }
  }

  Future<void> _speakSentence(String text) async {
    setState(() => hasHeardSentence = true);
    await flutterTts.setLanguage("en-IN");
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.1);
    await flutterTts.speak(text);
  }

  // ── Screens ──────────────────────────────────────────────────────────────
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
              colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.surface, shape: BoxShape.circle,
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.fact_check_rounded, color: AppColors.teal, size: 38),
            ),
            const SizedBox(height: 18),
            Text('True or False', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Listen to the sentence, then decide — is the statement TRUE or FALSE?',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        Text('How it works', style: AppText.head(17)),
        const SizedBox(height: 14),
        _stepCard(Icons.volume_up_rounded, AppColors.teal,   'Listen',      'Tap the speaker to hear the sentence.'),
        _stepCard(Icons.visibility_rounded, AppColors.purple, 'Read it',     'Tap "Show Statement" to see the claim.'),
        _stepCard(Icons.thumbs_up_down_rounded, AppColors.pink, 'Judge it', 'Decide if the statement is True or False!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.tealLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.teal, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(level, style: AppText.head(20, color: AppColors.teal)),
            ]),
            const Spacer(),
            Text('${questions.length} questions', style: AppText.body(13, color: AppColors.inkMuted)),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: "Let's Start!",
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
          Text("Brilliant work! Keep it up! 🌟",
              style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(level, style: AppText.head(52, color: AppColors.teal)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(
            label: 'Keep Going!',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.teal,
            onTap: () => setState(() {
              showLevelUpScreen = false;
              showIntro = true;
            }),
          ),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final current = questions[currentIndex];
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
              const SizedBox(width: 7),
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('$_correctInARow 🔥', style: AppText.head(14, color: AppColors.pink)),
                Text('Streak', style: AppText.body(10, color: AppColors.pink.withOpacity(0.75))),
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
                Text('$_score', style: AppText.head(14, color: AppColors.success)),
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
            child: Text('${currentIndex + 1}/${questions.length}',
                style: AppText.body(13, color: AppColors.inkSub)),
          ),
        ]),
        const SizedBox(height: 18),
        // Sentence card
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
              AppPill('Read this', bg: AppColors.tealLight, fg: AppColors.teal,
                  icon: Icons.menu_book_rounded),
              const Spacer(),
              GestureDetector(
                onTap: () => _speakSentence(current.sentence),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.tealLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.volume_up_rounded, color: AppColors.teal, size: 20),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Text(current.sentence,
                style: AppText.passage(18), textAlign: TextAlign.left),
            const SizedBox(height: 12),
            if (!showStatement)
              AppPrimaryBtn(
                label: hasHeardSentence ? 'Show Statement' : 'Listen first, then tap',
                icon: hasHeardSentence ? Icons.visibility_rounded : Icons.lock_rounded,
                color: hasHeardSentence ? AppColors.teal : AppColors.inkMuted,
                onTap: hasHeardSentence
                    ? () => setState(() => showStatement = true)
                    : () {},
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.purpleLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  '"${current.statement}"',
                  style: AppText.head(16, color: AppColors.purple),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 20),
        if (showStatement && !hasAnswered) ...[
          Row(children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => _handleAnswer(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.thumb_up_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text('True', style: AppText.head(16, color: Colors.white)),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _handleAnswer(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.thumb_down_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text('False', style: AppText.head(16, color: Colors.white)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 20),
        ],
        if (hasAnswered) ...[
          AnimatedBuilder(
            animation: _iconController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_iconController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: wasCorrect ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: (wasCorrect ? AppColors.success : AppColors.error).withOpacity(0.28),
                    width: 1.2,
                  ),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (wasCorrect ? AppColors.success : AppColors.error).withOpacity(0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      wasCorrect ? Icons.star_rounded : Icons.refresh_rounded,
                      color: wasCorrect ? AppColors.success : AppColors.error,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(wasCorrect ? 'Amazing! 🌟' : 'Keep going!',
                        style: AppText.head(15,
                            color: wasCorrect ? AppColors.success : AppColors.error)),
                    const SizedBox(height: 3),
                    Text(feedback,
                        style: AppText.body(13,
                            color: wasCorrect ? AppColors.success : AppColors.error)),
                  ])),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppPrimaryBtn(
            label: currentIndex < questions.length - 1 ? 'Next' : 'Restart',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.teal,
            onTap: _nextQuestion,
          ),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showConfetti) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(child: Lottie.asset('assets/confetti.json', repeat: false)),
      );
    }
    if (showLevelUpScreen) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'True or False',
        subtitle: showIntro ? null : 'Level $level',
        actions: showIntro
            ? null
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: AppPill(level,
                      bg: AppColors.tealLight,
                      fg: AppColors.teal,
                      icon: Icons.military_tech_outlined),
                ),
              ],
      ),
      body: showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
