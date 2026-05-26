import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';

class PunctuationExpressionPage extends StatefulWidget {
  const PunctuationExpressionPage({super.key});

  @override
  State<PunctuationExpressionPage> createState() =>
      _PunctuationExpressionPageState();
}

class _PunctuationExpressionPageState extends State<PunctuationExpressionPage>
    with SingleTickerProviderStateMixin {
  final List<String> cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  String _currentLevel = UserSession.cefrLevel;

  List<PunctuationItem> _questions = [];
  int _currentIndex = 0;
  int _totalCorrect = 0;
  int _totalAttempts = 0;

  FlutterTts flutterTts = FlutterTts();
  List<TextEditingController> _controllers = [];
  List<FocusNode> _focusNodes = [];
  int? _activeBlankIndex;

  bool _showIntro = true;
  bool _submitted = false;
  bool _isCorrect = false;

  final List<String> punctuationPad = [
    '.', ',', '?', '!', ':', ';', '"', "'", '(', ')', '-', '—',
  ];

  late AnimationController _iconController;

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
    final pool =
        punctuationItems.where((q) => q.level == _currentLevel).toList()
          ..shuffle();
    _questions = pool.take(10).toList();
    _currentIndex = 0;
    _prepareControllers();
    _showIntro = true;
    _submitted = false;
  }

  void _prepareControllers() {
    final current = _questions[_currentIndex];
    final blankCount = current.correctPunctuation.length;

    _controllers = List.generate(blankCount, (_) => TextEditingController());
    _focusNodes = List.generate(blankCount, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) {
          setState(() => _activeBlankIndex = index);
        }
      });
      return node;
    });
  }

  void _levelUp() async {
    final idx = cefrLevels.indexOf(_currentLevel);
    if (idx < cefrLevels.length - 1) {
      final newLevel = cefrLevels[idx + 1];

      await logActivityProgress(
        activity: 'Punctuation & Expression',
        category: 'Grammar',
        wpm: 0,
        correct: _totalCorrect,
        total: _totalAttempts,
        level: _currentLevel,
      );
      // Fluency = 20 XP max
      final result = ActivityResult(
        activityName: 'Punctuation & Expression',
        category: SkillCategory.Grammar,
        pointsScored: _totalAttempts > 0 ? (_totalCorrect * 20 ~/ _totalAttempts) : 0,
        totalPoints: 20,
      );
      await UserProgressManager().addResult(result);

      if (UserProgressManager().canLevelUpCEFR()) {
        final nextCefr = UserSession.getNextCefrLevel();
        await UserSession.setCefrLevel(nextCefr);
      }

      setState(() {
        _currentLevel = newLevel;
        _totalCorrect = 0;
        _totalAttempts = 0;
        _showIntro = true;
        _submitted = false;
      });

      await UserSession.setCorrectInARow(0);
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
                  gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFF59E0B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(AppColors.gold),
                ),
                child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text('Level Up! 🎉', style: AppText.head(24)),
              const SizedBox(height: 8),
              Text("You've advanced to level $newLevel!",
                  style: AppText.body(16, color: AppColors.inkSub), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              AppPrimaryBtn(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                color: AppColors.pink,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ]),
          ),
        ),
      );
    }
  }

  void _speak(String rawSentence) async {
    String cleaned =
        rawSentence
            .replaceAll(RegExp(r'__+|\|'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

    double pitch = 1.0;
    double rate = 0.48;

    if (cleaned.endsWith('!')) {
      pitch = 1.3;
      rate = 0.53;
    } else if (cleaned.endsWith('?')) {
      pitch = 1.2;
      rate = 0.51;
    }

    await flutterTts.setLanguage('en-IN');
    await flutterTts.setPitch(pitch);
    await flutterTts.setSpeechRate(rate);
    await flutterTts.setVolume(1.0);
    await flutterTts.speak(cleaned);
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
              colors: [Color(0xFFFFF0FB), Color(0xFFFEF3C7)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.format_quote_rounded, color: AppColors.pink, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Punctuation & Expression', style: AppText.head(22)),
            const SizedBox(height: 8),
            Text(
              'Fill in the missing punctuation marks to complete each sentence!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.volume_up_rounded,     AppColors.teal,   'Listen first',   'Tap the speaker to hear the sentence.'),
        _stepCard(Icons.format_quote_rounded,  AppColors.pink,   'Fill the gaps',  'Tap a blank then choose from the pad.'),
        _stepCard(Icons.stars_rounded,         AppColors.purple, 'Level up',       'Get 10 correct in a row to advance!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.pinkLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.pink, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(_currentLevel, style: AppText.head(20, color: AppColors.pink)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start Activity',
          icon: Icons.play_arrow_rounded,
          color: AppColors.pink,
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

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _questions.length) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        appBar: AppBarWidget(title: 'Punctuation & Expression', subtitle: 'Level $_currentLevel'),
        body: Center(
          child: Text("You've completed this level! 🎉", style: AppText.head(20), textAlign: TextAlign.center),
        ),
      );
    }

    if (_showIntro) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        appBar: AppBarWidget(title: 'Punctuation & Expression'),
        body: _introScreen(),
      );
    }

    final current = _questions[_currentIndex];
    final sentenceParts = current.sentenceWithBlanks.split(RegExp(r'__+|\|'));
    if (RegExp(r'(__+|\|)\s*$').hasMatch(current.sentenceWithBlanks)) {
      sentenceParts.add('');
    }

    final blankCount = current.correctPunctuation.length;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Punctuation & Expression',
        subtitle: 'Level $_currentLevel',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(_currentLevel, bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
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
                const Icon(Icons.check_circle_outline_rounded, size: 17, color: AppColors.pink),
                const SizedBox(width: 6),
                Text('$_totalCorrect ✓', style: AppText.head(13, color: AppColors.pink)),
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
            child: Column(children: [
              Row(children: [
                AppPill('Fill the gaps', bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.format_quote_rounded),
                const Spacer(),
                GestureDetector(
                  onTap: () => _speak(current.sentenceWithBlanks),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(AppRadius.sm)),
                    child: const Icon(Icons.volume_up_rounded, color: AppColors.teal, size: 20),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: List.generate(blankCount * 2 + 1, (i) {
                  if (i.isEven) {
                    return Text(
                      sentenceParts[i ~/ 2],
                      style: AppText.passage(18),
                    );
                  } else {
                    final idx = i ~/ 2;
                    final filled = _controllers[idx].text.isNotEmpty;
                    Color boxColor = AppColors.surface;
                    Color borderColor = AppColors.border;
                    if (_submitted) {
                      final ok = _controllers[idx].text == current.correctPunctuation[idx];
                      boxColor = ok ? AppColors.successLight : AppColors.errorLight;
                      borderColor = ok ? AppColors.success : AppColors.error;
                    } else if (filled) {
                      boxColor = AppColors.pinkLight;
                      borderColor = AppColors.pink;
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: boxColor,
                          border: Border.all(color: borderColor, width: 1.5),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: TextField(
                          controller: _controllers[idx],
                          focusNode: _focusNodes[idx],
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          style: AppText.head(18),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    );
                  }
                }),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          // Punctuation pad
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border, width: 1.5),
              boxShadow: AppShadows.soft,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Punctuation pad', style: AppText.body(13, color: AppColors.inkSub)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8, runSpacing: 8,
                alignment: WrapAlignment.center,
                children: punctuationPad.map((p) {
                  return GestureDetector(
                    onTap: () {
                      if (_activeBlankIndex != null) {
                        setState(() {
                          _controllers[_activeBlankIndex!].text = p;
                        });
                      }
                    },
                    child: Container(
                      width: 44, height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border, width: 1.5),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Text(p, style: AppText.head(20, color: AppColors.ink)),
                    ),
                  );
                }).toList(),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          if (!_submitted)
            AppPrimaryBtn(
              label: 'Submit',
              icon: Icons.check_rounded,
              color: AppColors.pink,
              onTap: () {
                final entered = _controllers.map((c) => c.text.trim()).toList();
                final expected = current.correctPunctuation;
                final correct = entered.length == expected.length &&
                    List.generate(expected.length, (i) => entered[i] == expected[i]).every((v) => v);
                _totalAttempts++;
                setState(() {
                  _submitted = true;
                  _isCorrect = correct;
                  if (correct) _totalCorrect++;
                  _iconController.forward(from: 0);
                });
              },
            )
          else ...[
            AnimatedBuilder(
              animation: _iconController,
              builder: (_, __) => Transform.scale(
                scale: 0.88 + (_iconController.value * 0.12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                  decoration: BoxDecoration(
                    color: _isCorrect ? AppColors.successLight : AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: (_isCorrect ? AppColors.success : AppColors.error).withOpacity(0.28), width: 1.2),
                  ),
                  child: Row(children: [
                    Icon(_isCorrect ? Icons.star_rounded : Icons.refresh_rounded,
                        color: _isCorrect ? AppColors.success : AppColors.error, size: 28),
                    const SizedBox(width: 12),
                    Expanded(child: Text(
                      _isCorrect ? 'Great punctuation! 🌟' : 'Try again! You can do it!',
                      style: AppText.head(14, color: _isCorrect ? AppColors.success : AppColors.error),
                    )),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              if (!_isCorrect) ...[
                Expanded(child: AppOutlineBtn(
                  label: 'Try Again',
                  icon: Icons.refresh_rounded,
                  color: AppColors.error,
                  onTap: () => setState(() => _submitted = false),
                )),
                const SizedBox(width: 12),
              ],
              Expanded(child: AppPrimaryBtn(
                label: 'Next',
                icon: Icons.arrow_forward_rounded,
                color: AppColors.pink,
                onTap: () async {
                  if (_isCorrect) {
                    final newStreak = UserSession.correctInARow + 1;
                    await UserSession.setCorrectInARow(newStreak);
                    if (newStreak >= 10) {
                      _levelUp();
                    } else {
                      setState(() {
                        _currentIndex++;
                        _submitted = false;
                        _prepareControllers();
                      });
                    }
                  } else {
                    await UserSession.setCorrectInARow(0);
                    setState(() {
                      _currentIndex++;
                      _submitted = false;
                      _prepareControllers();
                    });
                  }
                },
              )),
            ]),
          ],
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}
