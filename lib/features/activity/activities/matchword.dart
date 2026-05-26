import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/theme/ds.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/local/progresslogger.dart';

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
  int totalAttempts = 0;
  List<MatchWordItem> currentPool = [];
  int currentIndex = 0;
  bool showIntro = true;
  bool showFeedback = false;
  bool correct = false;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    currentLevel = UserSession.cefrLevel;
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
    totalAttempts++;
    final current = currentPool[currentIndex];
    final isCorrect = selected == current.answer;
    setState(() {
      showFeedback = true;
      correct = isCorrect;
      if (isCorrect) {
        correctInARow++;
        score++;
        UserProgressManager().addResult(ActivityResult(
          activityName: 'Match the Word',
          category: SkillCategory.Spelling,
          pointsScored: 1,
          totalPoints: 1,
        ));
        if (correctInARow >= 10) _levelUp();
      } else {
        correctInARow = 0;
        UserProgressManager().addResult(ActivityResult(
          activityName: 'Match the Word',
          category: SkillCategory.Spelling,
          pointsScored: 0,
          totalPoints: 1,
        ));
      }
    });
    _iconController.forward(from: 0);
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
      await logActivityProgress(
        activity: 'Match the Word',
        category: 'Spelling',
        wpm: 0,
        correct: score,
        total: totalAttempts,
        level: currentLevel,
      );
      // Spelling = 15 XP max
      final result = ActivityResult(
        activityName: 'Match the Word',
        category: SkillCategory.Spelling,
        pointsScored: totalAttempts > 0 ? (score * 15 ~/ totalAttempts) : 0,
        totalPoints: 15,
      );
      await UserProgressManager().addResult(result);
      if (UserProgressManager().canLevelUpCEFR()) {
        final nextCefr = UserSession.getNextCefrLevel();
        await UserSession.setCefrLevel(nextCefr);
      }
      if (!mounted) return;
      setState(() {
        currentLevel = newLevel;
        correctInARow = 0;
        score = 0;
        totalAttempts = 0;
      });
      _loadQuestions();
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(AppColors.gold),
                ),
                child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text('Level Up! 🎉', style: AppText.head(24)),
              const SizedBox(height: 8),
              Text("You've advanced to level $newLevel!",
                  style: AppText.body(16, color: AppColors.inkSub),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              AppPrimaryBtn(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                color: AppColors.purple,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ]),
          ),
        ),
      );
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
              child: const Icon(Icons.spellcheck_rounded, color: AppColors.purple, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Match the Word', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Listen to the word, then pick the correct spelling from the options!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.volume_up_rounded, AppColors.teal,   'Hear it',    'Tap the speaker to hear the word spoken aloud.'),
        _stepCard(Icons.spellcheck_rounded, AppColors.purple, 'Spot it',   'Choose the correct spelling from 4 options.'),
        _stepCard(Icons.stars_rounded,      AppColors.gold,   'Level up',  'Get 10 correct in a row to advance!'),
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
          label: "Let's Start!",
          icon: Icons.play_arrow_rounded,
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

  Widget _activityScreen() {
    final q = currentPool[currentIndex];
    final shuffled = [...q.options];
    if (!shuffled.contains(q.answer)) shuffled.add(q.answer);
    shuffled.shuffle();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        // Stats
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
            child: Text('${currentIndex + 1}/${currentPool.length}', style: AppText.body(13, color: AppColors.inkSub)),
          ),
        ]),
        const SizedBox(height: 18),
        // Word card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF0FB), Color(0xFFEDE9FE)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            AppPill('Listen & choose', bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.hearing_rounded),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => _speak(q.answer),
              child: Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: AppColors.purple,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(AppColors.purple),
                ),
                child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 34),
              ),
            ),
            const SizedBox(height: 12),
            Text('Tap to hear the word', style: AppText.body(13, color: AppColors.inkSub)),
          ]),
        ),
        const SizedBox(height: 20),
        if (!showFeedback)
          ...shuffled.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => _checkAnswer(opt),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border, width: 1.5),
                  boxShadow: AppShadows.soft,
                ),
                child: Text(opt, style: AppText.head(16), textAlign: TextAlign.center),
              ),
            ),
          )),
        if (showFeedback) ...[
          AnimatedBuilder(
            animation: _iconController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_iconController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: correct ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: (correct ? AppColors.success : AppColors.error).withOpacity(0.28),
                    width: 1.2,
                  ),
                ),
                child: Row(children: [
                  Icon(
                    correct ? Icons.star_rounded : Icons.refresh_rounded,
                    color: correct ? AppColors.success : AppColors.error,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    correct ? 'Great job! 🌟' : 'Oops! Try the next one.',
                    style: AppText.head(14, color: correct ? AppColors.success : AppColors.error),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (!correct) ...[
              Expanded(
                child: AppOutlineBtn(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  color: AppColors.error,
                  onTap: () => setState(() => showFeedback = false),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: AppPrimaryBtn(
                label: 'Next',
                icon: Icons.arrow_forward_rounded,
                onTap: _nextQuestion,
              ),
            ),
          ]),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Match the Word',
        subtitle: showIntro ? null : 'Level $currentLevel',
        actions: showIntro
            ? null
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: AppPill(currentLevel,
                      bg: AppColors.purpleLight,
                      fg: AppColors.purple,
                      icon: Icons.military_tech_outlined),
                ),
              ],
      ),
      body: showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
