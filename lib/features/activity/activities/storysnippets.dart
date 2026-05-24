import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/ds.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';

DateTime? _startTime;
DateTime? _endTime;
int totalAttempts = 0;

class StorySnippetsPage extends StatefulWidget {
  const StorySnippetsPage({super.key});

  @override
  State<StorySnippetsPage> createState() => _StorySnippetsPageState();
}

class _StorySnippetsPageState extends State<StorySnippetsPage>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  String _spokenAnswer = '';
  int score = 0;
  int correctStreak = 0;
  int levelIndex = 0;
  bool _showIntro = true;
  bool _showQuestion = false;
  bool _hasAnswered = false;
  bool _wasCorrect = false;
  bool _showConfetti = false;
  bool _showLevelUp = false;
  String _feedback = '';

  final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<CEFRActivity> currentStories = [];
  int _currentIndex = 0;

  late AnimationController _iconController;

  final Map<String, List<CEFRActivity>> storiesByLevel = {
    for (var level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'])
      level: cefrActivities.where((a) => a.level == level).toList(),
  };

  int _calculateWPM() {
    if (_startTime == null || _endTime == null || _spokenAnswer.trim().isEmpty) return 0;
    final durationInMinutes = _endTime!.difference(_startTime!).inSeconds / 60.0;
    final wordCount = _spokenAnswer.trim().split(RegExp(r'\s+')).length;
    return durationInMinutes > 0 ? (wordCount / durationInMinutes).round() : 0;
  }

  @override
  void initState() {
    super.initState();
    levelIndex = levels.indexOf(UserSession.cefrLevel);
    _loadStoriesForLevel();
    _iconController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _loadStoriesForLevel() {
    final level = levels[levelIndex];
    currentStories = List.from(storiesByLevel[level]!);
    currentStories.shuffle();
    _currentIndex = 0;
    _showQuestion = false;
    _hasAnswered = false;
    _feedback = '';
    _spokenAnswer = '';
  }

  void _speak(String text) async {
    await _tts.setLanguage("en-IN");
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  void _startListening() async {
    _spokenAnswer = '';
    bool available = await _speech.initialize(
      onStatus: (status) => setState(() => _isListening = status == 'listening'),
      onError: (error) => debugPrint('STT Error: $error'),
    );
    if (available) {
      _startTime = DateTime.now();
      _speech.listen(onResult: (val) => setState(() => _spokenAnswer = val.recognizedWords));
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
    _endTime = DateTime.now();
    _evaluate();
  }

  void _evaluate() {
    final originalWords = currentStories[_currentIndex].expectedKeywords.map((k) => k.toLowerCase()).toList();
    final spokenWords = _spokenAnswer.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ' ').split(' ');

    int matchCount = 0;
    for (final word in originalWords) {
      if (spokenWords.contains(word)) matchCount++;
    }
    totalAttempts++;
    setState(() {
      _wasCorrect = matchCount > 0;
      _hasAnswered = true;
      if (_wasCorrect) {
        score++;
        correctStreak++;
        _feedback = 'Great answer! 🌟';
        _iconController.forward(from: 0);
        if (correctStreak >= 10 && levelIndex < levels.length - 1) {
          _showConfetti = true;
          Future.delayed(const Duration(seconds: 3), () {
            setState(() {
              _showConfetti = false;
              _showLevelUp = true;
            });
          });
        }
      } else {
        correctStreak = 0;
        _feedback = 'Try answering in full sentences!';
        _iconController.forward(from: 0);
      }
    });
  }

  void _nextStory() {
    setState(() {
      _showQuestion = false;
      _spokenAnswer = '';
      _feedback = '';
      _hasAnswered = false;
      _wasCorrect = false;
      if (_currentIndex < currentStories.length - 1) {
        _currentIndex++;
      } else {
        _loadStoriesForLevel();
      }
    });
  }

  void _levelUp() {
    if (levelIndex < levels.length - 1) {
      final wpm = _calculateWPM();
      setState(() async {
        levelIndex++;
        await logActivityProgress(
          activity: 'Story Snippets',
          category: 'Comprehension',
          wpm: wpm,
          correct: score,
          total: totalAttempts,
          level: levels[levelIndex],
        );
        final result = ActivityResult(
          activityName: 'Story Snippets',
          category: SkillCategory.Comprehension,
          pointsScored: score,
          totalPoints: totalAttempts,
        );
        await UserProgressManager().addResult(result);
        if (UserProgressManager().canLevelUpCEFR()) {
          final nextCefr = UserSession.getNextCefrLevel();
          await UserSession.setCefrLevel(nextCefr);
        }
        await UserSession.setCefrLevel(levels[levelIndex]);
        score = 0;
        correctStreak = 0;
        totalAttempts = 0;
        _showLevelUp = false;
        _loadStoriesForLevel();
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
            gradient: const LinearGradient(colors: [Color(0xFFEDE9FE), Color(0xFFFEF3C7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.soft),
              child: const Icon(Icons.auto_stories_rounded, color: AppColors.purple, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Story Snippets', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Listen to story snippets and answer comprehension questions aloud!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        Text('How it works', style: AppText.head(17)),
        const SizedBox(height: 14),
        _stepCard(Icons.volume_up_rounded, AppColors.teal,   'Listen',      'Hear the story passage read aloud.'),
        _stepCard(Icons.question_answer_rounded, AppColors.purple, 'Answer', 'Tap the mic and answer the question.'),
        _stepCard(Icons.psychology_rounded, AppColors.gold,  'Think deep', 'Use full sentences for better scores!'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.md)),
          child: Row(children: [
            const AppIconBox(Icons.military_tech_rounded, color: AppColors.purple, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(levels[levelIndex], style: AppText.head(20, color: AppColors.purple)),
            ]),
          ]),
        ),
        const SizedBox(height: 28),
        AppPrimaryBtn(
          label: 'Start Activity',
          icon: Icons.play_arrow_rounded,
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
          Text("What a storyteller! 🌟", style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFEDE9FE), Color(0xFFFEF3C7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(levels[levelIndex], style: AppText.head(52, color: AppColors.purple)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(label: 'Keep Going!', icon: Icons.arrow_forward_rounded, onTap: _levelUp),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final current = currentStories[_currentIndex];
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
              Text('$score', style: AppText.head(13, color: AppColors.success)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        if (!_showQuestion) ...[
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
                AppPill('Story', bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.auto_stories_rounded),
                const Spacer(),
                GestureDetector(
                  onTap: () => _speak(current.passage),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(AppRadius.sm)),
                    child: const Icon(Icons.volume_up_rounded, color: AppColors.purple, size: 20),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              Text(current.passage, style: AppText.passage(17), textAlign: TextAlign.left),
            ]),
          ),
          const SizedBox(height: 20),
          AppPrimaryBtn(
            label: 'Show Question',
            icon: Icons.question_answer_rounded,
            onTap: () => setState(() {
              _showQuestion = true;
              _spokenAnswer = '';
              _hasAnswered = false;
              _wasCorrect = false;
              _feedback = '';
            }),
          ),
        ] else ...[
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
              AppPill('Question', bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.quiz_rounded),
              const SizedBox(height: 14),
              Text(current.question, style: AppText.head(16, color: AppColors.ink)),
            ]),
          ),
          const SizedBox(height: 20),
          // Mic button
          Column(children: [
            Text(
              _isListening ? 'Listening… speak clearly!' : 'Tap to answer aloud',
              style: AppText.body(14, color: _isListening ? AppColors.purple : AppColors.inkSub),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _isListening ? _stopListening : _startListening,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isListening
                        ? [AppColors.error, const Color(0xFFFF8A80)]
                        : [AppColors.purple, AppColors.purpleDark],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(_isListening ? AppColors.error : AppColors.purple),
                ),
                child: Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 36),
              ),
            ),
            const SizedBox(height: 10),
            Text(_isListening ? 'Tap to stop' : 'Tap mic to start', style: AppText.body(12, color: AppColors.inkMuted)),
          ]),
          if (_spokenAnswer.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border, width: 1),
                boxShadow: AppShadows.soft,
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('You said:', style: AppText.body(13, color: AppColors.inkSub)),
                const SizedBox(height: 6),
                Text(_spokenAnswer, style: AppText.body(15, color: AppColors.ink)),
              ]),
            ),
          ],
          if (_hasAnswered) ...[
            const SizedBox(height: 16),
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
            AppPrimaryBtn(label: 'Next Story', icon: Icons.arrow_forward_rounded, onTap: _nextStory),
          ],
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
        title: 'Story Snippets',
        subtitle: _showIntro ? null : 'Level ${levels[levelIndex]}',
        actions: _showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(levels[levelIndex], bg: AppColors.purpleLight, fg: AppColors.purple, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
