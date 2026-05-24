import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/local/user_session.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/theme/ds.dart';

class TongueTwisterChallenge extends StatefulWidget {
  const TongueTwisterChallenge({super.key});

  @override
  State<TongueTwisterChallenge> createState() => _TongueTwisterChallengeState();
}

class _TongueTwisterChallengeState extends State<TongueTwisterChallenge>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  late AnimationController _iconController;
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  String _spokenText = '';
  double _accuracy = 0;
  double _wps = 0.0;
  DateTime? _startTime;
  bool _submitted = false;
  bool _passed = false;
  bool _showIntro = true;
  bool _showLevelUpScreen = false;

  int _correctInARow = 0;
  int _score = 0;
  int _currentIndex = 0;
  int totalAttempts = 0;
  String _currentLevel = UserSession.cefrLevel;

  final List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  List<TongueTwister> _twisters = [];

  @override
  void initState() {
    super.initState();
    _loadTwisters();
    _initSpeech();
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

  void _loadTwisters() {
    _twisters =
        tongueTwisters.where((t) => t.level == _currentLevel).toList()
          ..shuffle();
    _currentIndex = 0;
    _correctInARow = 0;
    _score = 0;
    _spokenText = '';
    _accuracy = 0;
    _wps = 0;
    _submitted = false;
    _passed = false;
    totalAttempts = 0;
  }

  Future<void> _initSpeech() async {
    await _speech.initialize();
  }

  Future<void> _speak(String text) async {
    final rate = _ttsRateForLevel(_currentLevel);
    final pitch = _ttsPitchForLevel(_currentLevel);
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.speak(text);
  }

  Future<void> _startChallenge() async {
    final available = await _speech.initialize();
    if (!available) return;

    _startTime = DateTime.now();
    _spokenText = '';
    _submitted = false;

    _speech.listen(
      onResult: (result) {
        setState(() {
          _spokenText = result.recognizedWords;
        });
      },
      listenFor: const Duration(seconds: 120),
      pauseFor: const Duration(seconds: 20),
      partialResults: true,
      localeId: 'en_IN',
    );

    setState(() => _isListening = true);
  }

  void _stopChallenge() {
    _speech.stop();
    _evaluate();
    setState(() => _isListening = false);
  }

  void _evaluate() {
    final target = _twisters[_currentIndex].text;
    final duration = DateTime.now().difference(_startTime ?? DateTime.now());
    totalAttempts++;

    List<String> spokenWords =
        _spokenText
            .toLowerCase()
            .replaceAll(RegExp(r'[^\w\s]'), '')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .toList();

    List<String> targetWords =
        target
            .toLowerCase()
            .replaceAll(RegExp(r'[^\w\s]'), '')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .toList();

    int matched = 0;
    for (int i = 0; i < targetWords.length && i < spokenWords.length; i++) {
      if (spokenWords[i] == targetWords[i]) matched++;
    }

    setState(() {
      _accuracy =
          targetWords.isEmpty ? 0 : (matched / targetWords.length) * 100;
      _wps = spokenWords.length / (duration.inMilliseconds / 1000);
      _submitted = true;
      _passed = matched >= targetWords.length * 0.8;
    });

    if (_passed) {
      _correctInARow++;
      _score++;
      _iconController.forward(from: 0);
      if (_correctInARow >= 10) _levelUp();
    } else {
      _correctInARow = 0;
      _iconController.forward(from: 0);
    }
  }

  void _next() {
    setState(() {
      _spokenText = '';
      _accuracy = 0;
      _wps = 0;
      _submitted = false;
      _currentIndex = (_currentIndex + 1) % _twisters.length;
    });
  }

  Future<void> _levelUp() async {
    int index = levels.indexOf(_currentLevel);
    if (index < levels.length - 1) {
      final nextLevel = levels[index + 1];

      await logActivityProgress(
        activity: 'Tongue Twister Challenge',
        category: 'Reading Fluency',
        correct: _score,
        total: totalAttempts,
        level: _currentLevel,
        wpm: 0,
      );

      _currentLevel = nextLevel;
      await UserSession.setCefrLevel(nextLevel);

      setState(() {
        totalAttempts = 0;
        _score = 0;
        _correctInARow = 0;
        _showLevelUpScreen = true;
        _loadTwisters();
      });
    }
  }

  double _ttsRateForLevel(String level) {
    switch (level) {
      case 'A1': return 0.45;
      case 'A2': return 0.5;
      case 'B1': return 0.55;
      case 'B2': return 0.6;
      case 'C1': return 0.65;
      case 'C2': return 0.7;
      default:   return 0.5;
    }
  }

  double _ttsPitchForLevel(String level) {
    switch (level) {
      case 'A1': return 1.2;
      case 'A2': return 1.1;
      case 'B1': return 1.0;
      case 'B2': return 0.95;
      case 'C1': return 0.9;
      case 'C2': return 0.85;
      default:   return 1.0;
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
              child: const Icon(Icons.record_voice_over_rounded, color: AppColors.pink, size: 38),
            ),
            const SizedBox(height: 18),
            Text('Tongue Twister', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Listen, then speak each tongue twister clearly and quickly!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),
        _stepCard(Icons.volume_up_rounded,        AppColors.teal, 'Hear it first', 'Tap the speaker to hear how it sounds.'),
        _stepCard(Icons.mic_rounded,               AppColors.pink, 'Say it aloud',  'Tap the mic and read the twister clearly.'),
        _stepCard(Icons.speed_rounded,             AppColors.gold, 'Get 80%+',      'Match at least 80% of words to pass!'),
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
          Text('Fluency champion! 🌟', style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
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
              Text(_currentLevel, style: AppText.head(52, color: AppColors.pink)),
            ]),
          ),
          const SizedBox(height: 40),
          AppPrimaryBtn(
            label: 'Keep Going!',
            icon: Icons.arrow_forward_rounded,
            color: AppColors.pink,
            onTap: () {
              _loadTwisters();
              setState(() {
                _showLevelUpScreen = false;
                _showIntro = true;
              });
            },
          ),
        ]),
      ),
    ),
  );

  Widget _activityScreen() {
    final twister = _twisters[_currentIndex];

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
        ]),
        const SizedBox(height: 18),
        // Twister card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF0FB), Color(0xFFCCF5F2)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            AppPill('Speak clearly!', bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.record_voice_over_rounded),
            const SizedBox(height: 20),
            Text(
              twister.text,
              style: AppText.passage(20),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 24),
        // Mic + TTS buttons
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: _isListening ? _stopChallenge : _startChallenge,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: _isListening
                      ? LinearGradient(colors: [AppColors.error, AppColors.error.withOpacity(0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                      : LinearGradient(colors: [AppColors.pink, AppColors.pink.withOpacity(0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.glow(_isListening ? AppColors.error : AppColors.pink),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Text(_isListening ? 'Stop' : 'Start Speaking', style: AppText.head(15, color: Colors.white)),
                ]),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _speak(twister.text),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.tealLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.teal.withOpacity(0.3), width: 1.5),
              ),
              child: const Icon(Icons.volume_up_rounded, color: AppColors.teal, size: 24),
            ),
          ),
        ]),
        if (_spokenText.isNotEmpty || _submitted) ...[
          const SizedBox(height: 18),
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
              Text('You said:', style: AppText.body(13, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(_spokenText.isEmpty ? '…' : _spokenText, style: AppText.body(15, color: AppColors.ink)),
              if (_submitted) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (_accuracy >= 80 ? AppColors.successLight : AppColors.errorLight),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      '${_accuracy.toStringAsFixed(0)}% matched',
                      style: AppText.head(13, color: _accuracy >= 80 ? AppColors.success : AppColors.error),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(AppRadius.sm)),
                    child: Text('${_wps.toStringAsFixed(1)} wps', style: AppText.head(13, color: AppColors.teal)),
                  ),
                ]),
              ],
            ]),
          ),
        ],
        if (_submitted) ...[
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _iconController,
            builder: (_, __) => Transform.scale(
              scale: 0.88 + (_iconController.value * 0.12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: _passed ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: (_passed ? AppColors.success : AppColors.error).withOpacity(0.28), width: 1.2),
                ),
                child: Row(children: [
                  Icon(_passed ? Icons.star_rounded : Icons.refresh_rounded,
                      color: _passed ? AppColors.success : AppColors.error, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    _passed ? 'Great fluency! 🌟' : 'Oops! Try again to improve!',
                    style: AppText.head(14, color: _passed ? AppColors.success : AppColors.error),
                  )),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            if (!_passed) ...[
              Expanded(child: AppOutlineBtn(label: 'Try Again', icon: Icons.refresh_rounded, color: AppColors.error, onTap: _startChallenge)),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppPrimaryBtn(label: 'Next', icon: Icons.arrow_forward_rounded, color: AppColors.pink, onTap: _next)),
          ]),
        ],
        const SizedBox(height: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showLevelUpScreen) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Tongue Twister',
        subtitle: _showIntro ? null : 'Level $_currentLevel',
        actions: _showIntro ? null : [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(_currentLevel, bg: AppColors.pinkLight, fg: AppColors.pink, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }
}
