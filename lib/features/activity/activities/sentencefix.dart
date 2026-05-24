import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import 'package:lottie/lottie.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';

class FixTheSentencePage extends StatefulWidget {
  const FixTheSentencePage({super.key});

  @override
  State<FixTheSentencePage> createState() => _FixTheSentencePageState();
}

class _FixTheSentencePageState extends State<FixTheSentencePage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;
  List<FixSentenceItem> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int totalAttempts = 0;
  int _correctInARow = 0;
  bool _showIntro = true;
  bool _showLevelUp = false;
  bool _hasSubmitted = false;
  bool _wasCorrect = false;
  String _feedback = '';
  int? _selectedWordIndex;
  String _editedWord = '';
  List<String> _userWords = [];
  bool _showConfetti = false;
  final TextEditingController _editController = TextEditingController();

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _loadQuestionsForLevel(_currentLevel);
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _editController.addListener(() {
      setState(() {
        _editedWord = _editController.text;
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _editController.dispose();
    super.dispose();
  }

  void _loadQuestionsForLevel(String level) {
    final pool =
        fixSentenceQuestions.where((q) => q.level == level).toList()..shuffle();
    setState(() {
      _questions = pool.take(10).toList();
      _currentIndex = 0;
      _score = 0;
      _correctInARow = 0;
      _showIntro = true;
      _showLevelUp = false;
      _hasSubmitted = false;
      _feedback = '';
      _editedWord = '';
      _selectedWordIndex = null;
      _userWords = _questions.first.incorrect.split(' ');
    });
  }

  void _checkAnswer() {
    totalAttempts++;
    if (_selectedWordIndex != null) {
      _userWords.removeAt(_selectedWordIndex!);
      List<String> editedWords = _editedWord.trim().split(' ');
      editedWords = editedWords.where((word) => word.isNotEmpty).toList();
      _userWords.insertAll(_selectedWordIndex!, editedWords);
    }

    final correctWords = _questions[_currentIndex].correct.split(' ');
    final isCorrect = const ListEquality().equals(_userWords, correctWords);

    setState(() {
      _hasSubmitted = true;
      _wasCorrect = isCorrect;
      _feedback = isCorrect ? 'Great job!' : 'Try again!';
      _iconController.forward(from: 0);

      if (isCorrect) {
        _correctInARow++;
        _score++;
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
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _hasSubmitted = false;
      _feedback = '';
      _selectedWordIndex = null;
      _editedWord = '';
      _wasCorrect = false;
      _editController.clear();
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _userWords = _questions[_currentIndex].incorrect.split(' ');
      } else {
        _loadQuestionsForLevel(_currentLevel);
      }
    });
  }

  void _retry() {
    setState(() {
      _hasSubmitted = false;
      _feedback = '';
      _editedWord = '';
      _selectedWordIndex = null;
      _correctInARow = 0;
      _editController.clear();
      _userWords = _questions[_currentIndex].incorrect.split(' ');
    });
  }

  void _levelUp() {
    final idx = cefrLevels.indexOf(_currentLevel);
    if (idx < cefrLevels.length - 1) {
      final nextLevel = cefrLevels[idx + 1];

      setState(() async {
        await logActivityProgress(
          activity: 'Fix the Sentence',
          category: 'Grammar',
          wpm: 0,
          correct: _score,
          total: totalAttempts,
          level: _currentLevel,
        );
        final result = ActivityResult(
          activityName: 'Fix the Sentence',
          category: SkillCategory.Grammar,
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

  String _getNextLevel() {
    final idx = cefrLevels.indexOf(_currentLevel);
    return idx < cefrLevels.length - 1 ? cefrLevels[idx + 1] : _currentLevel;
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
              colors: [Color(0xFFEDE9FE), Color(0xFFDCFCE7)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.build_rounded, color: AppColors.purple, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Fix the Sentence', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Spot the error, tap the wrong word, and type the correction!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.search_rounded,   AppColors.purple, 'Find the error',    'Read the sentence and spot the mistake.'),
        _stepCard(Icons.touch_app_rounded, AppColors.teal,  'Tap the word',      'Tap the incorrect word to select it.'),
        _stepCard(Icons.edit_rounded,      AppColors.pink,  'Type the fix',      'Enter the correct word and submit!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.purple, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(_currentLevel, style: AppText.head(20, color: AppColors.purple)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start',
          icon: Icons.play_arrow_rounded,
          color: AppColors.purple,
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
          Text('Grammar hero! 🌟', style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFEDE9FE), Color(0xFFDCFCE7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(_getNextLevel(), style: AppText.head(52, color: AppColors.purple)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, color: AppColors.purple, onTap: _levelUp),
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
        // Sentence card with word chips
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
            AppPill('Tap the wrong word', bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.build_rounded),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.start,
              spacing: 8, runSpacing: 8,
              children: List.generate(_userWords.length, (index) {
                final isSelected = index == _selectedWordIndex;
                return GestureDetector(
                  onTap: _hasSubmitted ? null : () {
                    if (_selectedWordIndex != null && _selectedWordIndex != index) {
                      _userWords.removeAt(_selectedWordIndex!);
                      List<String> editedWords = _editedWord.trim().split(' ');
                      editedWords = editedWords.where((word) => word.isNotEmpty).toList();
                      _userWords.insertAll(_selectedWordIndex!, editedWords);
                    }
                    setState(() {
                      _selectedWordIndex = index;
                      _editedWord = _userWords[index];
                      _editController.text = _userWords[index];
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.purpleLight : AppColors.surface,
                      border: Border.all(
                        color: isSelected ? AppColors.purple : AppColors.border,
                        width: isSelected ? 2 : 1.5,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      boxShadow: isSelected ? AppShadows.soft : null,
                    ),
                    child: Text(
                      index == _selectedWordIndex ? _editedWord : _userWords[index],
                      style: AppText.body(16, color: isSelected ? AppColors.purple : AppColors.ink),
                    ),
                  ),
                );
              }),
            ),
            if (_selectedWordIndex != null && !_hasSubmitted) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.purple.withOpacity(0.4), width: 1.5),
                ),
                child: TextField(
                  controller: _editController,
                  textAlign: TextAlign.center,
                  style: AppText.head(16, color: AppColors.purple),
                  decoration: InputDecoration(
                    hintText: 'Type the correction',
                    hintStyle: AppText.body(15, color: AppColors.inkMuted),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                ),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        if (_feedback.isNotEmpty) ...[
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
          const SizedBox(height: 12),
        ],
        if (!_hasSubmitted)
          AppPrimaryBtn(
            label: 'Submit',
            icon: Icons.check_rounded,
            color: AppColors.purple,
            onTap: _checkAnswer,
          )
        else
          Row(children: [
            if (!_wasCorrect) ...[
              Expanded(child: AppOutlineBtn(label: 'Retry', icon: Icons.refresh_rounded, color: AppColors.error, onTap: _retry)),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppPrimaryBtn(label: 'Next', icon: Icons.arrow_forward_rounded, color: AppColors.purple, onTap: _nextQuestion)),
          ]),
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
        title: 'Fix the Sentence',
        subtitle: _showIntro ? null : 'Level $_currentLevel',
        actions: _showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(_currentLevel, bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
