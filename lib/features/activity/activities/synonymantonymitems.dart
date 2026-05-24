import 'package:flutter/material.dart';
import 'dart:math';
import 'package:lottie/lottie.dart';
import '../../../core/theme/ds.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class SynAntMatchPage extends StatefulWidget {
  const SynAntMatchPage({super.key});

  @override
  State<SynAntMatchPage> createState() => _SynAntMatchPageState();
}

class _SynAntMatchPageState extends State<SynAntMatchPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;

  List<SynAntQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctInARow = 0;
  int _score = 0;
  int totalAttempts = 0;
  bool _showIntro = true;
  bool _showLevelUp = false;
  bool _showConfetti = false;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  String _feedback = '';
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadQuestionsForLevel(_currentLevel);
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

  void _loadQuestionsForLevel(String level) {
    final pool = synAntQuestions.where((q) => q.level == level).toList()..shuffle();
    setState(() {
      _questions = pool.take(10).toList();
      _currentIndex = 0;
      _score = 0;
      _correctInARow = 0;
      _showIntro = true;
      _showLevelUp = false;
      _showConfetti = false;
      _hasAnswered = false;
      _feedback = '';
    });
  }

  void _checkAnswer(String selected, String correct) {
    setState(() {
      _hasAnswered = true;
      totalAttempts++;
      if (selected == correct) {
        _correctInARow++;
        _score++;
        _wasCorrect = true;
        _feedback = 'Brilliant! 🌟';
        _iconController.forward(from: 0);
        if (_correctInARow >= 10) {
          _showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              _showConfetti = false;
              _showLevelUp = true;
            });
          });
        }
      } else {
        _correctInARow = 0;
        _wasCorrect = false;
        _feedback = 'Not quite! Try again.';
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _hasAnswered = false;
      _feedback = '';
      _wasCorrect = false;
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
      } else {
        _questions.shuffle();
        _currentIndex = 0;
      }
    });
  }

  void _retryQuestion() {
    setState(() {
      _hasAnswered = false;
      _feedback = '';
      _wasCorrect = false;
    });
  }

  void _levelUp() {
    final idx = cefrLevels.indexOf(_currentLevel);
    if (idx < cefrLevels.length - 1) {
      final nextLevel = cefrLevels[idx + 1];
      setState(() async {
        await logActivityProgress(
          activity: 'Synonym & Antonym Match',
          category: 'Vocabulary',
          wpm: 0,
          correct: _score,
          total: totalAttempts,
          level: _currentLevel,
        );
        final result = ActivityResult(
          activityName: 'Synonym & Antonym Match',
          category: SkillCategory.Vocabulary,
          pointsScored: _score,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);
        if (UserProgressManager().canLevelUpCEFR()) {
          final nextCefr = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextCefr);
        }
        _currentLevel = nextLevel;
        await UserSession.setCefrLevel(nextLevel);
        totalAttempts = 0;
        _showLevelUp = false;
        _loadQuestionsForLevel(_currentLevel);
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
              colors: [Color(0xFFFFF0FB), Color(0xFFCCF5F2)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.compare_arrows_rounded, color: AppColors.teal, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Synonym & Antonym', style: AppText.head(24)),
            const SizedBox(height: 8),
            Text(
              'Match words to their synonyms (same meaning) or antonyms (opposite meaning)!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.visibility_rounded,   AppColors.purple, 'Read the word',  'See the target word on screen.'),
        _stepCard(Icons.compare_arrows_rounded, AppColors.teal, 'Match it',       'Pick the synonym or antonym from the options.'),
        _stepCard(Icons.stars_rounded,          AppColors.gold,  'Level up',       '10 correct in a row unlocks the next level!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.teal, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(_currentLevel, style: AppText.head(20, color: AppColors.teal)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start Game',
          icon: Icons.play_arrow_rounded,
          color: AppColors.teal,
          onTap: () => setState(() => _showIntro = false),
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
          Text("Amazing vocab skills! 🌟",
              style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFF0FB), Color(0xFFCCF5F2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(_currentLevel, style: AppText.head(52, color: AppColors.teal)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.teal, onTap: _levelUp),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final question = _questions[_currentIndex];
    final shuffledOptions = [...question.options];
    if (!shuffledOptions.contains(question.answer)) {
      shuffledOptions[Random().nextInt(shuffledOptions.length)] = question.answer;
    }
    shuffledOptions.shuffle();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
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
              Text('$_correctInARow 🔥', style: AppText.head(13, color: AppColors.pink)),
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
              Text('$_score', style: AppText.head(13, color: AppColors.success)),
            ]),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.full), boxShadow: AppShadows.soft),
            child: Text('${_currentIndex + 1}/${_questions.length}', style: AppText.body(13, color: AppColors.inkSub)),
          ),
        ]),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFF0FB), Color(0xFFCCF5F2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            AppPill('Pick the ${question.type}', bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.compare_arrows_rounded),
            const SizedBox(height: 20),
            Text(question.word, style: AppText.head(36, color: AppColors.ink), textAlign: TextAlign.center),
          ]),
        ),
        const SizedBox(height: 20),
        if (!_hasAnswered)
          ...shuffledOptions.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => _checkAnswer(opt, question.answer),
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
        if (_hasAnswered) ...[
          AnimatedBuilder(
            animation: _iconController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_iconController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: _wasCorrect ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: (_wasCorrect ? AppColors.success : AppColors.error).withOpacity(0.28), width: 1.2),
                ),
                child: Row(children: [
                  Icon(_wasCorrect ? Icons.star_rounded : Icons.refresh_rounded,
                      color: _wasCorrect ? AppColors.success : AppColors.error, size: 28),
                  const SizedBox(width: 12),
                  Text(_feedback, style: AppText.head(14, color: _wasCorrect ? AppColors.success : AppColors.error)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (!_wasCorrect) ...[
              Expanded(child: AppOutlineBtn(label: 'Retry', icon: Icons.refresh_rounded, color: AppColors.error, onTap: _retryQuestion)),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppPrimaryBtn(label: 'Next', icon: Icons.arrow_forward_rounded, color: AppColors.teal, onTap: _nextQuestion)),
          ]),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showConfetti) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(child: Lottie.asset('assets/confetti.json', repeat: false, width: 300, height: 300)),
      );
    }
    if (_showLevelUp) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Synonym & Antonym',
        subtitle: _showIntro ? null : 'Level $_currentLevel',
        actions: _showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(_currentLevel, bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
