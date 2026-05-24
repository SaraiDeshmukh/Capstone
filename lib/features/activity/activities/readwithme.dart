import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math';
import '../../../core/theme/ds.dart';
import '../../../data/model/cefr_data.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progresslogger.dart';
import '../../../core/local/progressmanager.dart';
import '../../../core/services/ai_coach_service.dart';
import '../../../core/services/whisper_service.dart';
import '../../../core/config/app_secrets.dart';
import '../../../core/services/daily_goal_service.dart';
import '../../../core/utils/string_similarity.dart';

// Design system tokens are provided by the shared AppColors / AppText /
// AppRadius / AppShadows classes — see lib/core/theme/ds.dart.

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE MICRO-WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

/// Rounded pill badge — level indicator, tags, etc.
class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.bg = AppColors.purpleLight, this.fg = AppColors.purple, this.icon});
  final String label;
  final Color bg, fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(label, style: AppText.head(12, color: fg)),
        ],
      ),
    );
  }
}

/// Small stat chip: icon + value + label stacked.
class _StatChip extends StatelessWidget {
  const _StatChip({required this.value, required this.label, required this.accent, required this.icon});
  final String value, label;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withOpacity(0.22), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: accent),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: AppText.head(14, color: accent)),
              Text(label,  style: AppText.body(10, color: accent.withOpacity(0.75))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rounded icon container — used in step cards, buttons, etc.
class _IconBox extends StatelessWidget {
  const _IconBox(this.icon, {this.color = AppColors.purple, this.size = 20, this.padding = 10});
  final IconData icon;
  final Color color;
  final double size, padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Full-width primary action button.
class _PrimaryBtn extends StatelessWidget {
  const _PrimaryBtn({required this.label, required this.onTap, this.icon, this.color = AppColors.purple});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label, style: AppText.head(16, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Full-width outlined secondary button.
class _OutlineBtn extends StatelessWidget {
  const _OutlineBtn({required this.label, required this.onTap, this.icon, this.color = AppColors.purple});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.6),
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 7)],
            Text(label, style: AppText.head(16, color: color)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────────────────

class ReadWithMePage extends StatefulWidget {
  const ReadWithMePage({super.key});

  @override
  State<ReadWithMePage> createState() => _ReadWithMePageState();
}

class _ReadWithMePageState extends State<ReadWithMePage>
    with TickerProviderStateMixin {
  // ── Engines ─────────────────────────────────────────────────────────────
  final FlutterTts _tts                = FlutterTts();
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final stt.SpeechToText _speech       = stt.SpeechToText();

  /// True when an OpenAI key is available → use Whisper.
  /// False → fall back to on-device speech_to_text (tuned).
  late final bool _useWhisper;

  bool    _recorderReady = false;
  bool    _transcribing  = false; // true while Whisper is processing audio
  String? _recordingPath;          // temp file path for the current recording

  // ── State ───────────────────────────────────────────────────────────────
  List<CEFRActivity> _sentences  = [];
  int     _index         = 0;
  String  _spokenText    = '';
  bool    _isListening   = false;
  bool    _showIntro     = true;
  int     _correctInARow = 0;
  int     _totalCorrect  = 0;
  String  _level         = UserSession.cefrLevel;
  String  _feedback      = '';
  bool    _showLevelUp   = false;
  bool    _wasCorrect    = false;
  DateTime? _startTime;
  DateTime? _endTime;

  // ── TTS karaoke + speed ─────────────────────────────────────────────────
  String  _ttsHighlightWord = '';   // word currently being spoken
  double  _ttsRate          = 0.38; // persisted reading speed

  // ── AI coach ────────────────────────────────────────────────────────────
  bool    _aiLoading        = false;
  String  _aiCoachFeedback  = '';

  final List<String> _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  // ── Animations ──────────────────────────────────────────────────────────
  late AnimationController _feedbackCtrl;  // scale pop on feedback card
  late AnimationController _pulseCtrl;     // mic pulse while listening
  late AnimationController _cardFadeCtrl;  // sentence card fade on next
  late Animation<double>   _pulseAnim;
  late Animation<double>   _cardFadeAnim;

  // ── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _useWhisper = AppSecrets.openAiApiKey.isNotEmpty;
    _loadSentences();
    _initTtsHandlers();
    _loadSpeed();

    _feedbackCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.14)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _cardFadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380))
      ..forward();
    _cardFadeAnim = CurvedAnimation(parent: _cardFadeCtrl, curve: Curves.easeOut);
  }

  void _initTtsHandlers() {
    // Use Indian English voice so learners hear familiar pronunciation.
    _tts.setLanguage('en-IN');
    // Karaoke: highlight the word currently being spoken.
    _tts.setProgressHandler((text, start, end, word) {
      if (mounted) setState(() => _ttsHighlightWord = word);
    });
    // Clear highlight when TTS finishes.
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _ttsHighlightWord = '');
    });
  }

  Future<void> _loadSpeed() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble('ttsRate');
    if (saved != null && mounted) setState(() => _ttsRate = saved);
  }

  Future<void> _saveSpeed(double rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('ttsRate', rate);
  }

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    _pulseCtrl.dispose();
    _cardFadeCtrl.dispose();
    _tts.stop();
    if (_recorderReady) _recorder.closeRecorder();
    _speech.cancel();
    super.dispose();
  }

  // ── Data helpers ─────────────────────────────────────────────────────────
  void _loadSentences() {
    _sentences = cefrActivities
        .where((a) => a.level == _level)
        .map((a) => CEFRActivity(
              passage: a.passage.trim(),
              question: '',
              expectedKeywords: [],
              level: a.level,
            ))
        .toList()
      ..shuffle();
  }

  // ── TTS / Speech ─────────────────────────────────────────────────────────
  void _speakSentence() async {
    setState(() => _ttsHighlightWord = '');
    await _tts.setSpeechRate(_ttsRate);
    await _tts.setPitch(1.0);
    if (_sentences.isNotEmpty) await _tts.speak(_sentences[_index].passage);
  }

  void _startListening() async {
    if (_useWhisper) {
      await _startWhisper();
    } else {
      await _startStt();
    }
  }

  // ── Whisper path ─────────────────────────────────────────────────────────
  Future<void> _startWhisper() async {
    try {
      if (!_recorderReady) {
        await _recorder.openRecorder();
        _recorderReady = true;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission denied.')),
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    _recordingPath = '${dir.path}/rwm_rec_${DateTime.now().millisecondsSinceEpoch}.aac';
    _startTime = DateTime.now();

    await _recorder.startRecorder(toFile: _recordingPath!, codec: Codec.aacADTS);
    if (mounted) setState(() { _isListening = true; _spokenText = ''; _aiCoachFeedback = ''; });
  }

  // ── STT path (on-device, tuned) ───────────────────────────────────────────
  Future<void> _startStt() async {
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (s == 'notListening' || s == 'done') {
          if (mounted && _isListening) {
            // Engine stopped on its own — treat as user tapping stop.
            _endTime = DateTime.now();
            setState(() => _isListening = false);
            _evaluate();
          }
        }
      },
      onError: (e) => debugPrint('STT error: ${e.errorMsg}'),
    );
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Microphone unavailable. Please allow microphone access in Settings.'),
            duration: Duration(seconds: 4),
          ),
        );
      }
      return;
    }
    if (!mounted) return;

    _startTime = DateTime.now();
    _speech.listen(
      onResult:      (v) => setState(() => _spokenText = v.recognizedWords),
      listenFor:     const Duration(seconds: 120),
      // Generous pause — children read slowly and pause between words.
      pauseFor:      const Duration(seconds: 5),
      localeId:      'en_IN',
      // Dictation mode keeps listening through natural sentence pauses instead
      // of stopping when it thinks a "command" is complete (the default).
      listenMode:    stt.ListenMode.dictation,
      partialResults: true,
      cancelOnError: false,  // a single recognition hiccup won't end the session
    );
    setState(() { _isListening = true; _spokenText = ''; _aiCoachFeedback = ''; });
  }

  /// Stops whichever engine is active, transcribes if Whisper, then evaluates.
  /// Returns a Future so [_nextSentence] can await it when user taps Next
  /// while still recording.
  Future<void> _stopListeningAndTranscribe() async {
    if (!_isListening) return;

    if (_useWhisper) {
      await _recorder.stopRecorder();
      _endTime = DateTime.now();
      if (!mounted) return;
      setState(() { _isListening = false; _transcribing = true; });

      String transcribed = '';
      if (_recordingPath != null) {
        try {
          final passage = _sentences.isEmpty ? null : _sentences[_index].passage;
          transcribed = await WhisperService.transcribe(
            _recordingPath!,
            prompt: passage, // guides Whisper toward the expected vocabulary
          );
        } on WhisperException catch (e) {
          debugPrint('WhisperService: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.message), duration: const Duration(seconds: 3)),
            );
          }
        } catch (e) {
          debugPrint('WhisperService unexpected error: $e');
        }
      }

      if (mounted) {
        setState(() { _spokenText = transcribed; _transcribing = false; });
        _evaluate();
      }
    } else {
      // STT path — result is already in _spokenText via partialResults.
      _speech.stop();
      _endTime = DateTime.now();
      setState(() => _isListening = false);
      _evaluate();
    }
  }

  // ── Evaluation ───────────────────────────────────────────────────────────
  void _evaluate() {
    if (_sentences.isEmpty) return;
    final target  = _clean(_sentences[_index].passage).split(' ');
    final spoken  = _clean(_spokenText).split(' ');
    final matched = _countMatches(target, spoken);
    final total   = max(target.length, spoken.length);
    final isPerfect = (matched / total) >= 0.95;

    setState(() {
      _wasCorrect = isPerfect;
      _feedback = isPerfect
          ? 'Brilliant! You nailed it!'
          : 'Nice try! Read slowly and clearly.';
      if (isPerfect) { _correctInARow++; _totalCorrect++; }
      else            { _correctInARow = 0; }
    });
    _feedbackCtrl.forward(from: 0);
    if (_correctInARow >= 10) _levelUp();
  }

  String _clean(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');

  /// Counts matched words using Levenshtein similarity (threshold ≥ 0.75).
  /// "elefant" vs "elephant" → similarity ≈ 0.78 → counted as correct.
  int _countMatches(List<String> target, List<String> spoken) =>
      countFuzzyMatches(target, spoken);

  // ── Navigation ───────────────────────────────────────────────────────────
  void _nextSentence() async {
    if (_isListening) {
      await _stopListeningAndTranscribe();
      await Future.delayed(const Duration(milliseconds: 1200));
    }

    final captured = _spokenText;

    // Guard: _startTime is only set when the mic activates. If the user skips
    // straight to "Next" without recording, treat WPM as 0 to avoid garbage values.
    final int wpm;
    if (_startTime == null) {
      wpm = 0;
    } else {
      final secs = (_endTime ?? DateTime.now())
          .difference(_startTime!)
          .inSeconds
          .clamp(1, 999);
      final wc = captured.trim().isEmpty
          ? 0
          : captured.trim().split(RegExp(r'\s+')).length;
      wpm = ((wc / secs) * 60).round();
    }

    // Accumulate active reading time toward today's daily goal.
    if (_startTime != null) {
      final readSecs = (_endTime ?? DateTime.now())
          .difference(_startTime!)
          .inSeconds;
      await DailyGoalService.addReadingSeconds(readSecs);
    }

    await logActivityProgress(
      activity: 'Read With Me',
      category: 'Reading Fluency',
      wpm: wpm,
      correct: _totalCorrect,
      total: _index + 1,
      level: _level,
    );
    final result = ActivityResult(
      activityName: 'Read With Me',
      category: SkillCategory.ReadingFluency,
      pointsScored: _totalCorrect,
      totalPoints: _index + 1,
    );
    await UserProgressManager().addResult(result);
    if (UserProgressManager().canLevelUpCEFR()) {
      await UserSession.setCefrLevel(UserSession.getNextCefrLevel());
    }

    setState(() {
      _spokenText       = '';
      _feedback         = '';
      _wasCorrect       = false;
      _aiCoachFeedback  = '';
      _ttsHighlightWord = '';
      if (_index < _sentences.length - 1) { _index++; }
      else { _loadSentences(); _index = 0; }
    });
    _cardFadeCtrl.forward(from: 0);
    _speakSentence();
  }

  Future<void> _levelUp() async {
    final i = _levels.indexOf(_level);
    if (i < _levels.length - 1) {
      _level = _levels[i + 1];
      await UserSession.setCefrLevel(_level);
      _correctInARow = 0;
      _loadSentences();
      _index = 0;
      setState(() => _showLevelUp = true);
    }
  }

  // ── AI Coach ─────────────────────────────────────────────────────────────
  Future<void> _fetchAiCoach() async {
    if (_sentences.isEmpty) return;
    final passage = _sentences[_index].passage;
    final target  = _clean(passage).split(' ');
    final spoken  = _clean(_spokenText).split(' ');
    final matched = _countMatches(target, spoken);

    setState(() { _aiLoading = true; _aiCoachFeedback = ''; });
    final reply = await AiCoachService.getPronunciationFeedback(
      targetPassage: passage,
      spokenText:    _spokenText,
      matchedWords:  matched,
      totalWords:    target.length,
    );
    if (mounted) setState(() { _aiLoading = false; _aiCoachFeedback = reply; });
  }

  // ── Speed control ─────────────────────────────────────────────────────────
  Widget _speedControl() {
    const speeds = [
      (emoji: '🐢', label: 'Slow',   rate: 0.25),
      (emoji: '📖', label: 'Normal', rate: 0.38),
      (emoji: '🐇', label: 'Fast',   rate: 0.55),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: speeds.map((s) {
        final selected = (_ttsRate - s.rate).abs() < 0.01;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: GestureDetector(
            onTap: () async {
              setState(() => _ttsRate = s.rate);
              await _saveSpeed(s.rate);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.purple : AppColors.purpleLight,
                borderRadius: BorderRadius.circular(AppRadius.full),
                boxShadow: selected ? AppShadows.soft : [],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(s.emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 5),
                Text(
                  s.label,
                  style: AppText.head(12,
                    color: selected ? Colors.white : AppColors.purple,
                  ),
                ),
              ]),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Karaoke passage ───────────────────────────────────────────────────────
  Widget _buildKaraokePassage(String passage) {
    if (passage.isEmpty) return const SizedBox.shrink();
    final words = passage.split(' ');
    final highlight = _ttsHighlightWord.toLowerCase().trim();

    return RichText(
      text: TextSpan(
        children: words.asMap().entries.map((entry) {
          final i    = entry.key;
          final word = entry.value;
          final isHit = highlight.isNotEmpty &&
              word.toLowerCase().replaceAll(RegExp(r'[^\w]'), '') ==
                  highlight.replaceAll(RegExp(r'[^\w]'), '');

          return TextSpan(
            text: i < words.length - 1 ? '$word ' : word,
            style: AppText.passage(22).copyWith(
              backgroundColor: isHit ? AppColors.gold.withOpacity(0.35) : Colors.transparent,
              color: isHit ? AppColors.ink : AppColors.ink,
              fontWeight: isHit ? FontWeight.w700 : FontWeight.w500,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_showLevelUp) return _levelUpScreen();
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: _appBar(),
      body: _showIntro ? _introScreen() : _activityScreen(),
    );
  }

  // ── AppBar ───────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() => AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    leading: Padding(
      padding: const EdgeInsets.only(left: 12),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.soft,
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.ink),
        ),
      ),
    ),
    title: Column(children: [
      Text('Read With Me', style: AppText.head(18)),
      if (!_showIntro)
        Text('Level $_level', style: AppText.body(12, color: AppColors.inkSub)),
    ]),
    centerTitle: true,
    actions: [
      if (!_showIntro)
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: _Pill(_level, icon: Icons.military_tech_outlined),
        ),
    ],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // INTRO SCREEN
  // ─────────────────────────────────────────────────────────────────────────
  Widget _introScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),

        // ── Hero card ──────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(children: [
            Container(
              width: 82, height: 82,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.mic_rounded, color: AppColors.purple, size: 40),
            ),
            const SizedBox(height: 18),
            Text('Read Aloud!', style: AppText.head(26)),
            const SizedBox(height: 8),
            Text(
              'Listen to the sentence, then read it aloud and see how well you do!',
              style: AppText.body(14, color: AppColors.inkSub),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: 28),

        // ── How it works ──────────────────────────────────────────────────
        Text('How it works', style: AppText.head(17)),
        const SizedBox(height: 14),
        _stepCard(Icons.volume_up_rounded, AppColors.teal,   'Listen first',   'Tap the speaker to hear the sentence read aloud.'),
        _stepCard(Icons.menu_book_rounded,  AppColors.pink,   'Read carefully', 'Look at the sentence and take your time with each word.'),
        _stepCard(Icons.mic_rounded,        AppColors.purple, 'Say it aloud',   'Tap the big mic button and read the sentence out loud.'),

        const SizedBox(height: 24),

        // ── Level info ────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.purpleLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            const _IconBox(Icons.military_tech_rounded, color: AppColors.purple, size: 22, padding: 10),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your current level', style: AppText.body(13, color: AppColors.inkSub)),
              Text(_level, style: AppText.head(20, color: AppColors.purple)),
            ]),
            const Spacer(),
            Text(
              '${_sentences.length} sentences',
              style: AppText.body(13, color: AppColors.inkMuted),
            ),
          ]),
        ),
        const SizedBox(height: 28),

        // ── CTA ───────────────────────────────────────────────────────────
        _PrimaryBtn(
          label: "Let's Start!",
          icon: Icons.play_arrow_rounded,
          onTap: () {
            setState(() => _showIntro = false);
            _speakSentence();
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
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.soft,
        ),
        child: Row(children: [
          _IconBox(icon, color: color, size: 22, padding: 11),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.head(14)),
            const SizedBox(height: 3),
            Text(desc,  style: AppText.body(13, color: AppColors.inkSub)),
          ])),
        ]),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ACTIVITY SCREEN
  // ─────────────────────────────────────────────────────────────────────────
  Widget _activityScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const SizedBox(height: 4),
        _statsRow(),
        const SizedBox(height: 18),
        FadeTransition(opacity: _cardFadeAnim, child: _sentenceCard()),
        const SizedBox(height: 26),
        _micSection(),
        const SizedBox(height: 22),
        if (_spokenText.isNotEmpty || _isListening || _transcribing) ...[
          _spokenSection(),
          const SizedBox(height: 16),
        ],
        if (_feedback.isNotEmpty) ...[
          _feedbackCard(),
          const SizedBox(height: 18),
        ],
        _actionButtons(),
        const SizedBox(height: 32),
      ]),
    );
  }

  // ── Stats row ────────────────────────────────────────────────────────────
  Widget _statsRow() => Row(children: [
    _StatChip(
      value: '$_correctInARow 🔥',
      label: 'Streak',
      accent: AppColors.pink,
      icon: Icons.local_fire_department_rounded,
    ),
    const SizedBox(width: 10),
    _StatChip(
      value: '$_totalCorrect',
      label: 'Correct',
      accent: AppColors.success,
      icon: Icons.check_circle_outline_rounded,
    ),
    const Spacer(),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: AppShadows.soft,
      ),
      child: Text('${_index + 1} / ${_sentences.length}', style: AppText.body(13, color: AppColors.inkSub)),
    ),
  ]);

  // ── Sentence card ────────────────────────────────────────────────────────
  Widget _sentenceCard() {
    final passage = _sentences.isEmpty ? '' : _sentences[_index].passage;
    final wordCount = passage.isEmpty ? 0 : passage.split(' ').length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Card header
        Row(children: [
          _Pill('Read this', bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.menu_book_rounded),
          const Spacer(),
          Semantics(
            label: 'Listen to the sentence',
            button: true,
            child: GestureDetector(
            onTap: _speakSentence,
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.purpleLight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(Icons.volume_up_rounded, color: AppColors.purple, size: 20),
            ),
          ),
          ), // end Semantics
        ]),

        const SizedBox(height: 14),

        // Speed control pills
        _speedControl(),

        const SizedBox(height: 20),

        // The actual passage — karaoke word highlighting while TTS plays
        _buildKaraokePassage(passage),

        const SizedBox(height: 18),

        // Footer meta
        Row(children: [
          const Icon(Icons.info_outline_rounded, size: 13, color: AppColors.inkMuted),
          const SizedBox(width: 5),
          Text('$wordCount words', style: AppText.body(12, color: AppColors.inkMuted)),
          const Spacer(),
          Text('Level $_level', style: AppText.body(12, color: AppColors.inkMuted)),
        ]),
      ]),
    );
  }

  // ── Mic section ──────────────────────────────────────────────────────────
  Widget _micSection() {
    final String statusLabel;
    final String hintLabel;
    if (_transcribing) {
      statusLabel = 'Transcribing with Whisper…';
      hintLabel   = 'Almost done!';
    } else if (_isListening) {
      statusLabel = _useWhisper
          ? 'Recording… speak clearly!'
          : 'Listening… take your time!';
      hintLabel   = 'Tap to stop';
    } else {
      statusLabel = 'Ready to read aloud?';
      hintLabel   = 'Tap mic to start';
    }

    return Column(children: [
      Text(
        statusLabel,
        style: AppText.body(14,
          color: _transcribing ? AppColors.teal
               : _isListening  ? AppColors.purple
               : AppColors.inkSub,
          w: (_isListening || _transcribing) ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      const SizedBox(height: 18),
      Semantics(
        label: _isListening ? 'Stop recording' : 'Start recording — tap to read aloud',
        button: true,
        child: GestureDetector(
          onTap: _transcribing
              ? null  // disabled while Whisper is working
              : (_isListening ? _stopListeningAndTranscribe : _startListening),
          child: AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _isListening ? _pulseAnim.value : 1.0,
              child: Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _transcribing
                        ? [AppColors.teal, const Color(0xFF26A69A)]
                        : _isListening
                            ? [AppColors.error, const Color(0xFFFF8A80)]
                            : [AppColors.purple, AppColors.purpleDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(
                    _transcribing ? AppColors.teal
                    : _isListening ? AppColors.error
                    : AppColors.purple,
                  ),
                ),
                child: _transcribing
                    ? const Padding(
                        padding: EdgeInsets.all(26),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(hintLabel, style: AppText.body(12, color: AppColors.inkMuted)),
    ]);
  }

  // ── Spoken text section ──────────────────────────────────────────────────
  Widget _spokenSection() {
    final target  = _sentences.isEmpty ? <String>[] : _clean(_sentences[_index].passage).split(' ');
    final spoken  = _clean(_spokenText).split(' ');
    final matched = _countMatches(target, spoken);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: AppShadows.soft,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header row
        Row(children: [
          const Icon(Icons.mic_none_rounded, size: 15, color: AppColors.inkSub),
          const SizedBox(width: 6),
          Text('You said:', style: AppText.body(13, color: AppColors.inkSub)),
          const Spacer(),
          if (_spokenText.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.10),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$matched / ${target.length} words matched',
                style: AppText.body(11, color: AppColors.success),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        // Content
        _transcribing
            // Whisper: waiting for API response
            ? Row(children: [
                const SizedBox(
                  width: 16, height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teal),
                ),
                const SizedBox(width: 10),
                Text('Transcribing with Whisper…', style: AppText.body(14, color: AppColors.teal)),
              ])
            : _isListening && _spokenText.isEmpty
                // Recording but no words yet (Whisper: always; STT: until first word)
                ? Row(children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, __) => Row(
                        children: List.generate(4, (i) => Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Container(
                            width: 5,
                            height: 8 + (i * 5 * _pulseCtrl.value),
                            decoration: BoxDecoration(
                              color: AppColors.purple.withOpacity(0.6 + i * 0.1),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        )),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _useWhisper ? 'Recording…' : 'Listening…',
                      style: AppText.body(14, color: AppColors.inkSub),
                    ),
                  ])
                // STT live partial results, or final transcript after stop
                : Text(
                    _spokenText.isEmpty ? 'Nothing heard yet.' : _spokenText,
                    style: AppText.body(15,
                      color: _spokenText.isEmpty ? AppColors.inkMuted : AppColors.ink,
                    ),
                  ),
      ]),
    );
  }

  // ── Feedback card ─────────────────────────────────────────────────────────
  Widget _feedbackCard() {
    final ok = _wasCorrect;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // ── Pass / fail banner ────────────────────────────────────────────────
      AnimatedBuilder(
        animation: _feedbackCtrl,
        builder: (_, __) => Transform.scale(
          scale: 0.88 + (_feedbackCtrl.value * 0.12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            decoration: BoxDecoration(
              color: ok ? AppColors.successLight : AppColors.errorLight,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: (ok ? AppColors.success : AppColors.error).withOpacity(0.28),
                width: 1.2,
              ),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (ok ? AppColors.success : AppColors.error).withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  ok ? Icons.star_rounded : Icons.refresh_rounded,
                  color: ok ? AppColors.success : AppColors.error,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  ok ? 'Amazing! 🌟' : 'Keep going!',
                  style: AppText.head(15, color: ok ? AppColors.success : AppColors.error),
                ),
                const SizedBox(height: 3),
                Text(_feedback, style: AppText.body(13, color: ok ? AppColors.success : AppColors.error)),
              ])),
            ]),
          ),
        ),
      ),

      // ── AI Coach section ───────────────────────────────────────────────────
      const SizedBox(height: 12),
      if (_aiLoading)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.purpleLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            const SizedBox(
              width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.purple),
            ),
            const SizedBox(width: 12),
            Text('AI Coach is thinking…', style: AppText.body(13, color: AppColors.purple)),
          ]),
        )
      else if (_aiCoachFeedback.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.purpleLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.purple.withOpacity(0.20), width: 1.2),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🤖', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('AI Coach', style: AppText.head(13, color: AppColors.purple)),
              const SizedBox(height: 4),
              Text(_aiCoachFeedback, style: AppText.body(13, color: AppColors.ink, height: 1.5)),
            ])),
          ]),
        )
      else
        OutlinedButton.icon(
          onPressed: _spokenText.isEmpty ? null : _fetchAiCoach,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.purple,
            side: const BorderSide(color: AppColors.purple, width: 1.4),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          icon: const Text('🤖', style: TextStyle(fontSize: 16)),
          label: Text('Ask AI Coach', style: AppText.head(14, color: AppColors.purple)),
        ),
    ]);
  }

  // ── Action buttons ────────────────────────────────────────────────────────
  Widget _actionButtons() {
    final showRetry = !_isListening && _spokenText.isNotEmpty && !_wasCorrect;
    return Row(children: [
      if (showRetry) ...[
        Expanded(
          child: _OutlineBtn(
            label: 'Try Again',
            icon: Icons.refresh_rounded,
            onTap: () => setState(() {
              _spokenText      = '';
              _feedback        = '';
              _wasCorrect      = false;
              _aiCoachFeedback = '';
              _transcribing    = false;
            }),
          ),
        ),
        const SizedBox(width: 12),
      ],
      Expanded(
        child: _PrimaryBtn(
          label: 'Next',
          icon: Icons.arrow_forward_rounded,
          onTap: _nextSentence,
        ),
      ),
    ]);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LEVEL-UP SCREEN
  // ─────────────────────────────────────────────────────────────────────────
  Widget _levelUpScreen() => Scaffold(
    backgroundColor: AppColors.pageBg,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          // Trophy
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFF59E0B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: AppShadows.glow(AppColors.gold),
            ),
            child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 58),
          ),
          const SizedBox(height: 32),
          Text('Level Up!', style: AppText.head(36)),
          const SizedBox(height: 10),
          Text("You're incredible! Keep reading! 🌟", style: AppText.body(17, color: AppColors.inkSub), textAlign: TextAlign.center),
          const SizedBox(height: 28),
          // New level badge
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(children: [
              Text('New Level', style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 6),
              Text(_level, style: AppText.head(52, color: AppColors.purple)),
            ]),
          ),
          const SizedBox(height: 40),
          _PrimaryBtn(
            label: 'Keep Going!',
            icon: Icons.arrow_forward_rounded,
            onTap: () => setState(() { _showIntro = true; _showLevelUp = false; }),
          ),
        ]),
      ),
    ),
  );
}
