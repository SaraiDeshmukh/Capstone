import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:lottie/lottie.dart';
import 'dart:math';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/utils/string_similarity.dart';

class UnifiedAssessmentStepper extends StatefulWidget {
  const UnifiedAssessmentStepper({super.key});
  @override
  State<UnifiedAssessmentStepper> createState() => _UnifiedAssessmentStepperState();
}

class _UnifiedAssessmentStepperState extends State<UnifiedAssessmentStepper>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool   _isListening              = false;
  String _spokenText               = '';
  String _comprehensionAnswer      = '';
  bool   _isComprehension          = false;
  bool   _hasReadComprehensionText = false;
  bool   _showLottie               = false;
  bool   _showFeedbackIcon         = false;
  bool   _lastAnswerCorrect        = false;

  late AnimationController _feedbackController;

  DateTime? _startTime;
  DateTime? _endTime;
  double _confidence = 1.0;

  List<CEFRActivity> readingTasks         = [];
  List<CEFRActivity> comprehensionTasks   = [];
  List<SpellingTask> spellingTasksSelected = [];
  List<JumbleTask>   jumbleTasksSelected   = [];
  List<String>       spellingInputs        = List.filled(6, '');
  List<List<String>> jumbledUserOrders     = List.generate(6, (_) => []);
  List<List<String>> jumbledWords          = [];

  final List<TextEditingController> _spellingControllers =
      List.generate(6, (_) => TextEditingController());

  List<int> pronunciationScores  = [];
  List<int> speedScores          = [];
  List<int> spellingScores       = [];
  List<int> grammarScores        = [];
  List<int> comprehensionScores  = [];

  int readingIndex      = 0;
  int comprehensionIndex = 0;
  int spellingIndex     = 0;
  int jumbleIndex       = 0;

  // ── Checkpoint keys ───────────────────────────────────────────────────────
  static const String _kCpStep         = 'assessment_step';
  static const String _kCpPron         = 'assessment_pronunciationScores';
  static const String _kCpComp         = 'assessment_comprehensionScores';
  static const String _kCpSpell        = 'assessment_spellingScores';
  static const String _kCpGram         = 'assessment_grammarScores';
  static const String _kCpReadIdx      = 'assessment_readingIndex';
  static const String _kCpCompIdx      = 'assessment_comprehensionIndex';
  static const String _kCpSpellIdx     = 'assessment_spellingIndex';
  static const String _kCpJumbleIdx    = 'assessment_jumbleIndex';

  /// Saves the current step and all accumulated scores to SharedPreferences.
  /// Called after every step transition so a restart resumes mid-assessment.
  Future<void> _saveCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kCpStep, _currentStep);
    await prefs.setString(_kCpPron,  jsonEncode(pronunciationScores));
    await prefs.setString(_kCpComp,  jsonEncode(comprehensionScores));
    await prefs.setString(_kCpSpell, jsonEncode(spellingScores));
    await prefs.setString(_kCpGram,  jsonEncode(grammarScores));
    await prefs.setInt(_kCpReadIdx,   readingIndex);
    await prefs.setInt(_kCpCompIdx,   comprehensionIndex);
    await prefs.setInt(_kCpSpellIdx,  spellingIndex);
    await prefs.setInt(_kCpJumbleIdx, jumbleIndex);
  }

  /// Restores a previous checkpoint if one exists.
  Future<void> _restoreCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStep = prefs.getInt(_kCpStep);
    if (savedStep == null || savedStep <= 0) return; // nothing to restore

    List<int> _decode(String key) {
      final raw = prefs.getString(key);
      if (raw == null) return [];
      return List<int>.from(jsonDecode(raw) as List);
    }

    if (mounted) {
      setState(() {
        _currentStep        = savedStep;
        pronunciationScores = _decode(_kCpPron);
        comprehensionScores = _decode(_kCpComp);
        spellingScores      = _decode(_kCpSpell);
        grammarScores       = _decode(_kCpGram);
        readingIndex        = prefs.getInt(_kCpReadIdx)   ?? 0;
        comprehensionIndex  = prefs.getInt(_kCpCompIdx)   ?? 0;
        spellingIndex       = prefs.getInt(_kCpSpellIdx)  ?? 0;
        jumbleIndex         = prefs.getInt(_kCpJumbleIdx) ?? 0;
      });
    }
  }

  /// Clears the checkpoint once the assessment is fully complete.
  Future<void> _clearCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      _kCpStep, _kCpPron, _kCpComp, _kCpSpell, _kCpGram,
      _kCpReadIdx, _kCpCompIdx, _kCpSpellIdx, _kCpJumbleIdx,
    ]) {
      await prefs.remove(key);
    }
  }

  // ── init ─────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

    readingTasks = levels.map((l) =>
        (cefrActivities.where((a) => a.level == l).toList()..shuffle()).first).toList();
    comprehensionTasks = levels.map((l) =>
        (cefrActivities.where((a) => a.level == l).toList()..shuffle()).last).toList();
    spellingTasksSelected = levels.map((l) =>
        (spellingTasks.where((t) => t.level == l).toList()..shuffle()).first).toList();
    jumbleTasksSelected = levels.map((l) =>
        (jumbleTasks.where((j) => j.level == l).toList()..shuffle()).first).toList();
    jumbledWords = jumbleTasksSelected
        .map((j) => List<String>.from(j.words)..shuffle()).toList();

    _feedbackController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    // Attempt to resume a previously interrupted assessment.
    _restoreCheckpoint();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    for (final c in _spellingControllers) { c.dispose(); }
    super.dispose();
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  String _normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();

  void _clearSpeechFields() {
    if (_isListening) _speech.stop();
    setState(() {
      _spokenText          = '';
      _comprehensionAnswer = '';
      _isListening         = false;
      _isComprehension     = false;
      _confidence          = 1.0;
    });
  }

  void _tryAgain() { _clearSpeechFields(); _startTime = null; _endTime = null; }

  void _showFeedback(bool correct) {
    setState(() { _lastAnswerCorrect = correct; _showFeedbackIcon = true; });
    _feedbackController.forward(from: 0);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _showFeedbackIcon = false);
    });
  }

  void _nextStep() {
    setState(() {
      if (_currentStep == 1 && readingIndex < 6) {
        final score = _evaluatePronunciation(readingTasks[readingIndex].passage);
        pronunciationScores.add(score);
        _showFeedback(score >= 5);
        readingIndex++;
        if (readingIndex < 6) { _clearSpeechFields(); return; }
      } else if (_currentStep == 2 && comprehensionIndex < 6) {
        if (_hasReadComprehensionText) {
          final score = _evaluateComprehension(comprehensionTasks[comprehensionIndex].expectedKeywords);
          comprehensionScores.add(score);
          _showFeedback(score >= 5);
          comprehensionIndex++;
          _hasReadComprehensionText = false;
          if (comprehensionIndex < 6) { _clearSpeechFields(); return; }
        } else { _hasReadComprehensionText = true; return; }
      } else if (_currentStep == 3 && spellingIndex < 6) {
        final input  = spellingInputs[spellingIndex];
        final answer = spellingTasksSelected[spellingIndex].answer;
        final score  = input.trim().isEmpty ? 0 : _evaluateSpelling(input, answer);
        spellingScores.add(score);
        _showFeedback(score >= 2);
        spellingIndex++;
        if (spellingIndex < 6) { spellingInputs[spellingIndex] = ''; _spellingControllers[spellingIndex].clear(); }
        if (spellingIndex < 6) return;
      } else if (_currentStep == 4 && jumbleIndex < 6) {
        final score = _evaluateJumble(jumbledUserOrders[jumbleIndex], jumbleTasksSelected[jumbleIndex].correctOrder);
        grammarScores.add(score);
        _showFeedback(score >= 4);
        jumbleIndex++;
        if (jumbleIndex < 6) return;
      }

      if (_currentStep == 4 && jumbleIndex == 6) {
        final total = (pronunciationScores.fold(0, (a, b) => a + b) +
            speedScores.fold(0, (a, b) => a + b) +
            spellingScores.fold(0, (a, b) => a + b) +
            grammarScores.fold(0, (a, b) => a + b) +
            comprehensionScores.fold(0, (a, b) => a + b)).toInt();
        UserSession.setCefrLevel(_mapCEFRLevel(total));
        _showLottie = true;
        // Assessment is done — clear checkpoint so a restart starts fresh.
        _clearCheckpoint();
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() { _showLottie = false; _currentStep++; });
        });
        return;
      }
      _currentStep++;
    });
    // Persist progress after every step so a restart can resume here.
    _saveCheckpoint();
  }

  void _startListening() async {
    _spokenText = '';
    _comprehensionAnswer = '';
    final ok = await _speech.initialize(
      onStatus: (v) => setState(() => _isListening = v == 'listening'),
      onError: (_) {},
    );
    if (ok) {
      _speech.listen(onResult: (v) {
        setState(() {
          if (_isComprehension) _comprehensionAnswer = v.recognizedWords;
          else                  _spokenText          = v.recognizedWords;
          _confidence = v.confidence;
        });
      });
    }
  }

  void _stopListening() {
    _speech.stop();
    _endTime = DateTime.now();
    setState(() => _isListening = false);
  }

  /// Scores pronunciation using Levenshtein similarity (threshold ≥ 0.75).
  /// A word like "elefant" still scores against "elephant" instead of 0.
  int _evaluatePronunciation(String passage) {
    final spoken  = _normalize(_spokenText).split(' ');
    final target  = _normalize(passage).split(' ');
    final matched = countFuzzyMatches(target, spoken);
    return target.isEmpty ? 0 : ((matched / target.length) * 5).round();
  }

  int _evaluateComprehension(List<String> keywords) {
    int m = 0;
    for (final k in keywords) {
      if (_comprehensionAnswer.toLowerCase().contains(k)) m++;
    }
    return (m / keywords.length * 5).round();
  }

  int _evaluateSpelling(String input, String answer) =>
      input.toLowerCase() == answer.toLowerCase() ? 2 : 0;

  int _evaluateJumble(List<String> user, List<String> correct) {
    int m = 0;
    for (int i = 0; i < correct.length && i < user.length; i++) {
      if (user[i] == correct[i]) m++;
    }
    return ((m / correct.length) * 4).round();
  }

  String _mapCEFRLevel(int total) {
    if (total <= 16) return 'A1';
    if (total <= 32) return 'A2';
    if (total <= 48) return 'B1';
    if (total <= 64) return 'B2';
    if (total <= 80) return 'C1';
    return 'C2';
  }

  // ── build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final total = (pronunciationScores.fold(0, (a, b) => a + b) +
        speedScores.fold(0, (a, b) => a + b) +
        spellingScores.fold(0, (a, b) => a + b) +
        grammarScores.fold(0, (a, b) => a + b) +
        comprehensionScores.fold(0, (a, b) => a + b)).toInt();
    final level = _mapCEFRLevel(total);

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: AppShadows.soft),
              child: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.ink),
            ),
          ),
        ),
        title: Text('CEFR Assessment', style: AppText.head(18)),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.purple),
            ),
            child: Stepper(
              key: ValueKey(_currentStep),
              type: StepperType.horizontal,
              currentStep: _currentStep,
              onStepContinue: _currentStep < 5 ? _nextStep : null,
              controlsBuilder: (context, _) => _currentStep < 5
                  ? Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: AppPrimaryBtn(label: 'Next →', onTap: _nextStep),
                    )
                  : const SizedBox(),
              steps: [
                Step(
                  title: Text('Welcome', style: AppText.body(12)),
                  content: _stepCard(Column(children: [
                    const AppIconBox(Icons.rocket_launch_rounded, color: AppColors.purple, size: 32, padding: 14),
                    const SizedBox(height: 16),
                    Text("Let's find your reading level!", style: AppText.head(20), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(
                      "You'll go through Reading, Comprehension, Spelling, and Word Jumble — just do your best!",
                      style: AppText.body(14, color: AppColors.inkSub),
                      textAlign: TextAlign.center,
                    ),
                  ])),
                ),
                Step(
                  title: Text('Reading', style: AppText.body(12)),
                  content: _stepCard(_buildReadingStep()),
                ),
                Step(
                  title: Text('Comprehension', style: AppText.body(12)),
                  content: _stepCard(_buildComprehensionStep()),
                ),
                Step(
                  title: Text('Spelling', style: AppText.body(12)),
                  content: _stepCard(_buildSpellingStep()),
                ),
                Step(
                  title: Text('Jumble', style: AppText.body(12)),
                  content: _stepCard(_buildJumbleStep()),
                ),
                Step(
                  title: Text('Results', style: AppText.body(12)),
                  content: _stepCard(_buildResultsStep(total, level)),
                ),
              ],
            ),
          ),
          if (_showLottie) Positioned.fill(
            child: Lottie.asset('assets/confetti.json', repeat: false, fit: BoxFit.cover),
          ),
          if (_showFeedbackIcon) _buildFeedbackOverlay(),
        ],
      ),
    );
  }

  // ── Step card wrapper ─────────────────────────────────────────────────────
  Widget _stepCard(Widget child) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      boxShadow: AppShadows.card,
      border: Border.all(color: AppColors.border, width: 1.2),
    ),
    child: child,
  );

  // ── Reading step ──────────────────────────────────────────────────────────
  Widget _buildReadingStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Read this passage aloud as clearly as you can!',
        style: AppText.head(15)),
    const SizedBox(height: 14),
    Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        readingIndex < 6 ? readingTasks[readingIndex].passage : 'Done!',
        style: AppText.passage(18),
      ),
    ),
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: _micBtn()),
      const SizedBox(width: 10),
      Expanded(child: AppOutlineBtn(label: 'Try Again', icon: Icons.refresh_rounded, onTap: _tryAgain)),
    ]),
    if (_spokenText.isNotEmpty) ...[
      const SizedBox(height: 12),
      _spokenDisplay('Spoken: $_spokenText'),
    ],
  ]);

  // ── Comprehension step ────────────────────────────────────────────────────
  Widget _buildComprehensionStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Read and answer the question in full sentences.', style: AppText.head(15)),
    const SizedBox(height: 14),
    if (!_hasReadComprehensionText) ...[
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Text(
          comprehensionIndex < 6 ? comprehensionTasks[comprehensionIndex].passage : 'Done!',
          style: AppText.passage(17),
        ),
      ),
      const SizedBox(height: 14),
      AppPrimaryBtn(
        label: 'Done Reading →',
        icon: Icons.check_rounded,
        color: AppColors.teal,
        onTap: () => setState(() => _hasReadComprehensionText = true),
      ),
    ] else ...[
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Text(
          comprehensionIndex < 6 ? comprehensionTasks[comprehensionIndex].question : 'Done!',
          style: AppText.body(15, color: AppColors.purple),
        ),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _micBtn(comprehension: true)),
        const SizedBox(width: 10),
        Expanded(child: AppOutlineBtn(label: 'Try Again', icon: Icons.refresh_rounded, onTap: _tryAgain)),
      ]),
      if (_comprehensionAnswer.isNotEmpty) ...[
        const SizedBox(height: 12),
        _spokenDisplay('Answer: $_comprehensionAnswer'),
      ],
    ],
  ]);

  // ── Spelling step ─────────────────────────────────────────────────────────
  Widget _buildSpellingStep() => spellingIndex < 6
      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Fill in the blanks to spell the correct word!', style: AppText.head(15)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.pinkLight, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Text(spellingTasksSelected[spellingIndex].prompt, style: AppText.body(15)),
          ),
          const SizedBox(height: 16),
          _buildBlankBoxes(spellingTasksSelected[spellingIndex].answer),
          const SizedBox(height: 16),
          AppTextField(
            controller: _spellingControllers[spellingIndex],
            hint: 'Type your answer here',
            icon: Icons.edit_rounded,
            onChanged: (val) => setState(() => spellingInputs[spellingIndex] = val),
          ),
        ])
      : Center(child: Text('Section complete! 🎉', style: AppText.head(18, color: AppColors.success)));

  // ── Jumble step ───────────────────────────────────────────────────────────
  Widget _buildJumbleStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Arrange the words to make a correct sentence!', style: AppText.head(15)),
    const SizedBox(height: 14),
    _buildDragAndDropJumble(),
  ]);

  // ── Results step ──────────────────────────────────────────────────────────
  Widget _buildResultsStep(int total, String level) => Column(children: [
    Container(
      width: 88, height: 88,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.purple, AppColors.purpleDark]),
        shape: BoxShape.circle,
        boxShadow: AppShadows.glow(AppColors.purple),
      ),
      child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 44),
    ),
    const SizedBox(height: 20),
    Text('Assessment Complete!', style: AppText.head(22), textAlign: TextAlign.center),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)]),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(children: [
        Text('Your CEFR Level', style: AppText.body(13, color: AppColors.inkSub)),
        const SizedBox(height: 6),
        Text(level, style: AppText.head(52, color: AppColors.purple)),
        Text('$total / 96 points', style: AppText.body(13, color: AppColors.inkMuted)),
      ]),
    ),
    const SizedBox(height: 16),
    _scoreRow('Reading Fluency', pronunciationScores.fold(0, (a, b) => a + b), AppColors.purple),
    _scoreRow('Comprehension',   comprehensionScores.fold(0, (a, b) => a + b), AppColors.teal),
    _scoreRow('Spelling',        spellingScores.fold(0, (a, b) => a + b),      AppColors.pink),
    _scoreRow('Grammar',         grammarScores.fold(0, (a, b) => a + b),       AppColors.gold),
    const SizedBox(height: 20),
    Text(
      level == 'C2'
          ? '🌟 Outstanding! Keep exploring new challenges.'
          : '🚀 Want to level up? Try our activities to improve.',
      style: AppText.body(14, color: AppColors.inkSub),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 20),
    if (FirebaseAuth.instance.currentUser != null)
      AppPrimaryBtn(
        label: 'Go to Dashboard',
        icon: Icons.dashboard_rounded,
        onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
      )
    else ...[
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.warning.withOpacity(0.4)),
        ),
        child: Text(
          '⚠️  Your results are not saved yet.\nSign in to keep your CEFR level and access activities.',
          style: AppText.body(13, color: AppColors.ink),
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 14),
      AppPrimaryBtn(
        label: 'Sign In to Save Results',
        icon: Icons.login_rounded,
        color: AppColors.success,
        onTap: () => Navigator.pushNamed(context, '/signin'),
      ),
      const SizedBox(height: 10),
      GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/signup'),
        child: Text("Don't have an account? Sign Up",
            style: AppText.body(13, color: AppColors.inkSub)),
      ),
    ],
  ]);

  Widget _scoreRow(String label, int score, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: AppText.body(13))),
      Text('$score pts', style: AppText.head(13, color: color)),
    ]),
  );

  // ── Mic button ────────────────────────────────────────────────────────────
  Widget _micBtn({bool comprehension = false}) => Semantics(
    label: _isListening
        ? 'Stop recording'
        : 'Start speaking — tap to record your answer',
    button: true,
    child: ElevatedButton.icon(
      onPressed: () {
        if (_isListening) { _stopListening(); }
        else {
          if (comprehension) setState(() => _isComprehension = true);
          _startTime = DateTime.now();
          _startListening();
        }
      },
      icon: Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded),
      label: Text(_isListening ? 'Stop' : 'Speak', style: AppText.head(14, color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: _isListening ? AppColors.error : AppColors.purple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        elevation: 0,
      ),
    ),
  );

  Widget _spokenDisplay(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(text, style: AppText.body(14, color: AppColors.inkSub)),
  );

  // ── Feedback overlay ──────────────────────────────────────────────────────
  Widget _buildFeedbackOverlay() => Positioned(
    top: 120,
    child: AnimatedBuilder(
      animation: _feedbackController,
      builder: (_, __) => Transform.scale(
        scale: 1 + (_feedbackController.value * 0.4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: _lastAnswerCorrect ? AppColors.successLight : AppColors.errorLight,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: AppShadows.soft,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
              _lastAnswerCorrect ? Icons.star_rounded : Icons.refresh_rounded,
              color: _lastAnswerCorrect ? AppColors.success : AppColors.error,
              size: 28,
            ),
            const SizedBox(width: 10),
            Text(
              _lastAnswerCorrect ? 'Great job!' : 'Keep going!',
              style: AppText.head(16,
                  color: _lastAnswerCorrect ? AppColors.success : AppColors.error),
            ),
          ]),
        ),
      ),
    ),
  );

  // ── Blank boxes (spelling) ────────────────────────────────────────────────
  Widget _buildBlankBoxes(String answer) {
    final input = spellingInputs[spellingIndex];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(answer.length, (i) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 36, height: 44,
        decoration: BoxDecoration(
          color: i < input.length ? AppColors.purpleLight : AppColors.borderLight,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(
            color: i < input.length ? AppColors.purple : AppColors.border,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          i < input.length ? input[i].toUpperCase() : '',
          style: AppText.head(18, color: AppColors.purple),
        ),
      )),
    );
  }

  // ── Drag & Drop Jumble ────────────────────────────────────────────────────
  Widget _buildDragAndDropJumble() {
    if (jumbleIndex >= jumbledWords.length) {
      return Center(child: Text('Section complete! 🎉', style: AppText.head(18, color: AppColors.success)));
    }
    final correct  = jumbleTasksSelected[jumbleIndex].correctOrder;
    final placed   = jumbledUserOrders[jumbleIndex];
    final available = jumbledWords[jumbleIndex];

    return Column(children: [
      // Drop targets
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(correct.length, (i) => DragTarget<String>(
            onAccept: (data) => setState(() {
              placed.add(data);
              available.remove(data);
            }),
            builder: (_, candidates, __) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(minWidth: 64, maxWidth: 120),
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < placed.length ? AppColors.purpleLight : AppColors.borderLight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: i < placed.length ? AppColors.purple : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: Text(
                i < placed.length ? placed[i] : '',
                style: AppText.head(13, color: AppColors.purple),
                textAlign: TextAlign.center,
              ),
            ),
          )),
        ),
      ),
      const SizedBox(height: 16),
      // Draggable tiles
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: available.map((word) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Draggable<String>(
              data: word,
              feedback: Material(color: Colors.transparent, child: _wordTile(word, dragging: true)),
              childWhenDragging: Opacity(opacity: 0.35, child: _wordTile(word)),
              child: _wordTile(word),
            ),
          )).toList(),
        ),
      ),
    ]);
  }

  Widget _wordTile(String word, {bool dragging = false}) => Container(
    constraints: const BoxConstraints(minWidth: 64, maxWidth: 120),
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: dragging
            ? [AppColors.purpleDark, AppColors.purple]
            : [AppColors.purple, AppColors.purpleDark],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      boxShadow: dragging ? AppShadows.glow(AppColors.purple) : AppShadows.soft,
    ),
    child: Text(word, style: AppText.head(13, color: Colors.white), textAlign: TextAlign.center),
  );
}
