import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/level_recorder.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/flo_draws.dart';
import '../../../core/widgets/levelup_screen.dart';
import '../../../core/widgets/picture.dart';
import '../../../core/widgets/reading_ruler.dart';
import '../../../data/flo_lines.dart';
import '../activity_info.dart';
import '../level_gate.dart';
import 'results_view.dart';
import 'round.dart';

export '../activity_info.dart';
export 'round.dart';

/// The frame around every game: Flo's introduction, the same top bar, the
/// feedback after each answer, and the results at the end. A game only has to
/// supply its questions and draw one of them.
class ActivityShell<T> extends StatefulWidget {
  const ActivityShell({
    super.key,
    required this.info,
    required this.pool,
    required this.levelOf,
    required this.idOf,
    required this.question,
    this.sayAloud,
    this.taskEveryTime = false,
    this.wpm,
    this.beforeQuestions,
  });

  final ActivityInfo info;

  /// All the questions, for every level.
  final List<T> pool;
  final String Function(T) levelOf;

  /// Something that is different for every question.
  final String Function(T) idOf;

  /// Draws a question. It calls [Round.submit] when the child has answered.
  final Widget Function(BuildContext context, T item, Round round) question;

  /// What to read out when "Read the questions to me" is on, one line after
  /// the other. The task comes first, and is only read when it is a new one.
  final List<String> Function(T)? sayAloud;

  /// Reads the task with every question.
  final bool taskEveryTime;

  /// Words read per minute, for the reading-aloud games.
  final int Function()? wpm;

  /// A page to show before the first question, such as the cards to learn.
  final Widget Function(
    BuildContext context,
    List<T> items,
    VoidCallback start,
  )?
  beforeQuestions;

  @override
  State<ActivityShell<T>> createState() => _ActivityShellState<T>();
}

enum _Stage { intro, warmUp, playing, levelUp, results }

class _ActivityShellState<T> extends State<ActivityShell<T>> {
  _Stage _stage = _Stage.intro;
  List<T> _items = [];
  Round _round = Round(1);
  RoundOutcome? _outcome;
  bool _busy = false;

  /// The task that Flo read out last in this round.
  String? _lastTask;

  final _scroll = ScrollController();

  /// Time spent on questions. Each one counts for two minutes at most, in case
  /// the child walked away.
  int _seconds = 0;
  final _questionClock = Stopwatch();

  ActivityInfo get info => widget.info;

  @override
  void dispose() {
    Speaker.instance.stop();
    _round.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) return;
    _busy = true;
    unawaited(Speaker.instance.stop());
    final level = UserSession.cefrLevel;
    final pool = widget.pool.where((q) => widget.levelOf(q) == level).toList();
    final items = await pickQuestions(
      game: info.savedName,
      pool: pool,
      idOf: widget.idOf,
      count: info.questions,
    );
    _busy = false;
    if (!mounted) return;
    setState(() {
      _items = items;
      _round.dispose();
      _round = Round(items.length)..addListener(_onRound);
      _outcome = null;
      _seconds = 0;
      _lastTask = null;
      _stage = widget.beforeQuestions == null ? _Stage.playing : _Stage.warmUp;
    });
    _questionClock
      ..reset()
      ..start();
    if (_stage == _Stage.playing) _readQuestion();
  }

  void _onRound() {
    if (mounted) setState(() {});
  }

  void _stopClock() {
    _seconds += min(_questionClock.elapsed.inSeconds, 120);
    _questionClock
      ..reset()
      ..start();
  }

  void _readQuestion() {
    final say = widget.sayAloud;
    if (say == null || !Speaker.instance.autoRead.value) return;
    final lines = say(_items[_round.index]);
    final known = lines.first == _lastTask && !widget.taskEveryTime;
    _lastTask = lines.first;
    Speaker.instance.sayAll(known ? lines.sublist(1) : lines);
  }

  Future<void> _next() async {
    unawaited(Speaker.instance.stop());
    _stopClock();
    if (!_round.isLast) {
      _round.next();
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _readQuestion();
      return;
    }
    if (_busy) return;
    _busy = true;
    RoundOutcome? outcome;
    if (_round.counted > 0) {
      outcome = await saveRound(
        activity: info.savedName,
        category: info.skill,
        correct: _round.right,
        total: _round.counted,
        maxXp: info.maxXp,
        seconds: _seconds,
        wpm: widget.wpm?.call() ?? 0,
      );
    }
    _busy = false;
    if (!mounted) return;
    setState(() {
      _outcome = outcome;
      _stage = outcome?.newLevel == null ? _Stage.results : _Stage.levelUp;
    });
  }

  void _skip() {
    _round.skip();
    _next();
  }

  /// Opens "Find my level", then comes back to the first page of the game.
  Future<void> _findLevel() async {
    unawaited(Speaker.instance.stop());
    await Navigator.pushNamed(context, '/assessment');
    if (mounted) setState(() => _stage = _Stage.intro);
  }

  Future<void> _leave() async {
    final playing = _stage == _Stage.playing || _stage == _Stage.warmUp;
    if (playing && (_round.index > 0 || _round.answered)) {
      final left = _round.total - _round.index - (_round.answered ? 1 : 0);
      final stop = await askYesNo(
        context,
        title: 'Stop playing?',
        message:
            left > 0
                ? 'Only $left more to go! If you stop now, this round will not be saved.'
                : 'Tap Next to save your round first!',
        yes: 'Stop',
        no: 'Keep playing',
      );
      if (!stop || !mounted) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the level changes somewhere else.
    context.watch<UserSession>();
    if (_stage == _Stage.levelUp) {
      return LevelUpScreen(
        newLevel: _outcome!.newLevel!,
        onContinue: () => setState(() => _stage = _Stage.results),
      );
    }
    return PopScope(
      canPop: _stage == _Stage.intro || _stage == _Stage.results,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBg,
        appBar:
            _stage == _Stage.playing
                ? _RoundBar(info: info, round: _round, onLeave: _leave)
                : PageHeader(info.title, onBack: _leave),
        body: switch (_stage) {
          _Stage.intro =>
            asksForLevel(info)
                ? _LevelFirstView(info: info, onFindLevel: _findLevel)
                : _IntroView(info: info, onStart: _start),
          _Stage.warmUp => widget.beforeQuestions!(context, _items, () {
            _stopClock();
            setState(() => _stage = _Stage.playing);
            _readQuestion();
          }),
          _Stage.playing => _playing(),
          _ => ResultsView(
            info: info,
            round: _round,
            outcome: _outcome,
            onAgain: _start,
            onFindLevel: asksForLevel(info) ? _findLevel : null,
          ),
        },
      ),
    );
  }

  Widget _playing() {
    final item = _items[_round.index];
    return Column(
      children: [
        Expanded(
          child: ReadingRulerOverlay(
            child: DotGridBackground(
              child: SizedBox.expand(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                  child: PageWidth(
                    child: DyslexiaReadingWidth(
                      child: KeyedSubtree(
                        key: ValueKey('${_round.hashCode}-${_round.index}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            widget.question(context, item, _round),
                            if (info.needsMic && !_round.answered) ...[
                              const SizedBox(height: 14),
                              Center(
                                child: AppTextButton(
                                  'Skip this one',
                                  onTap: _skip,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_round.mark case final mark?)
          _FeedbackPanel(mark: mark, last: _round.isLast, onNext: _next),
      ],
    );
  }
}

// ─── Before the game ──────────────────────────────────────────────────────────

class _IntroView extends StatelessWidget {
  const _IntroView({required this.info, required this.onStart});
  final ActivityInfo info;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 740;
    return FitPage(
      buttons: [
        AppButton(
          "Let's go!",
          big: true,
          icon: Icons.play_arrow_rounded,
          onTap: onStart,
        ),
      ],
      children: [
        AppCard(
          color: info.color,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
          child: Column(
            children: [
              AppCard(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  children: [
                    Text(
                      info.intro,
                      textAlign: TextAlign.center,
                      style: AppText.body(21, w: FontWeight.w800, height: 1.3),
                    ),
                    const SizedBox(height: 8),
                    SpeakButton(info.intro, auto: true),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: short ? 150 : 230),
                child: FloDraws(
                  picture: info.picture,
                  line: info.intro,
                  seconds: info.introSeconds,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            AppTag(
              levelName(UserSession.cefrLevel),
              color: levelColor(UserSession.cefrLevel),
            ),
            AppTag('${info.questions} questions'),
            AppTag('Up to ${info.maxXp} XP', color: AppColors.sunLight),
          ],
        ),
        if (info.needsMic) ...[
          const SizedBox(height: 10),
          const NoteBox(
            'You need a microphone. If your browser asks, tap “Allow”.',
            icon: Icons.mic_rounded,
            color: AppColors.surface,
          ),
        ],
        const SizedBox(height: 6),
        ValueListenableBuilder<bool>(
          valueListenable: Speaker.instance.autoRead,
          builder:
              (_, on, __) => SwitchRow(
                icon: Icons.record_voice_over_rounded,
                title: 'Read the questions to me',
                value: on,
                onChanged: Speaker.instance.setAutoRead,
              ),
        ),
      ],
    );
  }
}

/// Shown instead of the introduction after one round, as long as the child's
/// level is not known.
class _LevelFirstView extends StatelessWidget {
  const _LevelFirstView({required this.info, required this.onFindLevel});
  final ActivityInfo info;
  final VoidCallback onFindLevel;

  @override
  Widget build(BuildContext context) => FitPage(
    buttons: [
      AppButton(
        'Find my level',
        big: true,
        icon: Icons.play_arrow_rounded,
        onTap: onFindLevel,
      ),
      const SizedBox(height: 10),
      AppButton.outline(
        'More games',
        icon: Icons.apps_rounded,
        onTap: () => Navigator.of(context).pop(),
      ),
    ],
    children: [
      AppCard(
        color: info.color,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          children: [
            const Picture('ui_level', size: 90),
            const SizedBox(height: 8),
            FloSays(
              child: Column(
                children: [
                  Text(
                    FloLines.levelFirst,
                    textAlign: TextAlign.center,
                    style: AppText.body(21, w: FontWeight.w800, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  const SpeakButton(FloLines.levelFirst, auto: true),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

// ─── During the game ──────────────────────────────────────────────────────────

class _RoundBar extends StatelessWidget implements PreferredSizeWidget {
  const _RoundBar({
    required this.info,
    required this.round,
    required this.onLeave,
  });
  final ActivityInfo info;
  final Round round;
  final VoidCallback onLeave;

  @override
  Size get preferredSize => const Size.fromHeight(78);

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.pageBg,
    shape: const Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 76,
        child: PageWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                RoundIconButton(
                  Icons.close_rounded,
                  label: 'Stop playing',
                  onTap: onLeave,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Question ${round.index + 1} of ${round.total}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(17, w: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      AppProgressBar(
                        fraction:
                            (round.index + (round.answered ? 1 : 0)) /
                            round.total,
                        color: info.color,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  label: '${round.right} right so far',
                  excludeSemantics: true,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.sunLight,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 24,
                          color: AppColors.sunDeep,
                        ),
                        const SizedBox(width: 4),
                        Text('${round.right}', style: AppText.head(20)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const _cheers = ['Yes!', 'Brilliant!', 'You got it!', 'Super!', 'Well done!'];
const _comforts = ['Nearly!', 'Good try!', 'Not quite!', 'So close!'];

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.mark,
    required this.last,
    required this.onNext,
  });
  final Mark mark;
  final bool last;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final words = mark.ok ? _cheers : _comforts;
    // The same mark always gets the same word, so it doesn't flicker.
    final title = words[identityHashCode(mark) % words.length];
    final say = mark.say ?? mark.answer;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder:
          (_, t, child) =>
              FractionalTranslation(translation: Offset(0, t), child: child),
      child: Material(
        color: mark.ok ? AppColors.leafLight : AppColors.orangeLight,
        shape: const Border(top: BorderSide(color: AppColors.ink, width: 2)),
        child: SafeArea(
          top: false,
          child: PageWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          mark.ok
                              ? Icons.check_circle_rounded
                              : Icons.lightbulb_rounded,
                          size: 34,
                          color: mark.ok ? AppColors.success : AppColors.notYet,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.sizeOf(context).height * 0.3,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: AppText.head(
                                      22,
                                      color:
                                          mark.ok
                                              ? AppColors.success
                                              : AppColors.notYet,
                                    ),
                                  ),
                                  if (!mark.ok && mark.answer != null) ...[
                                    const SizedBox(height: 2),
                                    Text.rich(
                                      TextSpan(
                                        style: AppText.body(18),
                                        children: [
                                          const TextSpan(
                                            text: 'The right answer: ',
                                          ),
                                          TextSpan(
                                            text: mark.answer,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (mark.tip != null) ...[
                                    const SizedBox(height: 2),
                                    Text(mark.tip!, style: AppText.body(17)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (say != null) ...[
                          const SizedBox(width: 8),
                          SpeakButton(say, label: 'Read the answer to me'),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    last ? 'See my stars' : 'Next',
                    color: mark.ok ? AppColors.leafDeep : AppColors.primary,
                    icon:
                        last ? Icons.star_rounded : Icons.arrow_forward_rounded,
                    onTap: onNext,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
