import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/ds.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

class WhatHappensNextPage extends StatefulWidget {
  const WhatHappensNextPage({super.key});

  @override
  State<WhatHappensNextPage> createState() => _WhatHappensNextPageState();
}

class _WhatHappensNextPageState extends State<WhatHappensNextPage>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  String _currentLevel = UserSession.cefrLevel;
  List<WhatHappensNextQuestion> _questions = [];
  int _index = 0;
  int _correctInARow = 0;
  int _score = 0;
  int _totalAttempts = 0;
  bool _showIntro = true;
  String _feedback = '';
  bool _hasAnswered = false;
  bool _showLevelUpScreen = false;
  bool _showConfetti = false;
  bool _wasCorrect = false;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadLevel();
    _iconController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _loadLevel() {
    final levelQuestions = whatHappensNextQuestions.where((q) => q.level == _currentLevel).toList()..shuffle();
    setState(() {
      _questions = levelQuestions.take(10).toList();
      _index = 0;
      _score = 0;
      _correctInARow = 0;
      _feedback = '';
      _hasAnswered = false;
      _showLevelUpScreen = false;
    });
  }

  void _speak(String text) async {
    await _tts.setLanguage("en-IN");
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  void _checkAnswer(String selected) {
    final correct = _questions[_index].correct;
    _totalAttempts++;
    setState(() {
      _hasAnswered = true;
      _wasCorrect = selected == correct;
      if (_wasCorrect) {
        _correctInARow++;
        _score++;
        _feedback = 'Great prediction! 🌟';
        if (_correctInARow >= 10) {
          _showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              _showConfetti = false;
              _showLevelUpScreen = true;
            });
          });
        }
      } else {
        _correctInARow = 0;
        _feedback = "Hmm, not quite! Keep thinking.";
      }
      _iconController.forward(from: 0);
    });
  }

  void _next() {
    setState(() {
      _feedback = '';
      _hasAnswered = false;
      _index = (_index + 1) % _questions.length;
    });
  }

  Future<void> _levelUp() async {
    await logActivityProgress(
      activity: 'What Happens Next?',
      category: 'Comprehension',
      wpm: 0,
      correct: _score,
      total: _totalAttempts,
      level: _currentLevel,
    );
    final result = ActivityResult(
      activityName: 'What Happens Next?',
      category: SkillCategory.Comprehension,
      pointsScored: _score,
      totalPoints: _totalAttempts,
    );
    await UserProgressManager().addResult(result);
    if (UserProgressManager().canLevelUpCEFR()) {
      final nextCefr = UserSession.getNextCefrLevel();
      await UserSession.setCefrLevel(nextCefr);
    }
    final i = cefrLevels.indexOf(_currentLevel);
    if (i < cefrLevels.length - 1) {
      _currentLevel = cefrLevels[i + 1];
      await UserSession.setCefrLevel(_currentLevel);
    }
    _score = 0;
    _correctInARow = 0;
    _totalAttempts = 0;
    _loadLevel();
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
            gradient: const LinearGradient(colors: [Color(0xFFFEF3C7), Color(0xFFEDE9FE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.auto_stories_rounded, color: AppColors.gold, size: 38),
            ),
            const SizedBox(height: 18),
            Text('What Happens Next?', style: AppText.head(24)),
            const SizedBox(height: 8),
            Text(
              'Listen to a story snippet and predict what happens next!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.volume_up_rounded, AppColors.teal,   'Listen',     'Hear the story snippet aloud.'),
        _stepCard(Icons.psychology_rounded, AppColors.purple, 'Think',     'What do you think happens next?'),
        _stepCard(Icons.touch_app_rounded,  AppColors.gold,   'Choose',    'Pick the most likely outcome!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.goldLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.gold, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(_currentLevel, style: AppText.head(20, color: AppColors.gold)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: "Let's Go!",
          icon: Icons.play_arrow_rounded,
          color: AppColors.gold,
          onTap: () {
            setState(() => _showIntro = false);
            _speak(_questions[_index].snippet);
          },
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
          Text("Super storytelling! 🌟", style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFEF3C7), Color(0xFFEDE9FE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(_currentLevel, style: AppText.head(52, color: AppColors.gold)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.gold, onTap: _levelUp),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final question = _questions[_index];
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
            child: Text('${_index + 1}/${_questions.length}', style: AppText.body(13, color: AppColors.inkSub)),
          ),
        ]),
        const SizedBox(height: 18),
        // Story card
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
              AppPill('Story', bg: AppColors.goldLight, fg: AppColors.gold, icon: Icons.auto_stories_rounded),
              const Spacer(),
              GestureDetector(
                onTap: () => _speak(question.snippet),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: AppColors.goldLight, borderRadius: BorderRadius.circular(AppRadius.sm)),
                  child: const Icon(Icons.volume_up_rounded, color: AppColors.gold, size: 20),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Text(question.snippet, style: AppText.passage(17), textAlign: TextAlign.left),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Text('What happens next?', style: AppText.head(14, color: AppColors.purple)),
        ),
        const SizedBox(height: 16),
        if (!_hasAnswered)
          ...question.options.map((opt) => Padding(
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
                child: Text(opt, style: AppText.body(15, color: AppColors.ink)),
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
                  Expanded(child: Text(_feedback, style: AppText.head(14, color: _wasCorrect ? AppColors.success : AppColors.error))),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppPrimaryBtn(
            label: _index < _questions.length - 1 ? 'Next' : 'Restart',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.gold,
            onTap: _next,
          ),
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
    if (_showLevelUpScreen) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'What Happens Next?',
        subtitle: _showIntro ? null : 'Level $_currentLevel',
        actions: _showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(_currentLevel, bg: AppColors.goldLight, fg: AppColors.gold, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
