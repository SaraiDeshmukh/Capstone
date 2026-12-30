import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/progressmanager.dart';
import '../../../core/local/user_session.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/picture.dart';
import '../../activity/activity_info.dart';
import '../../activity/pages/activitiespage.dart';
import '../widgets/progress_detail.dart';
import '../widgets/progress_parts.dart';

/// How a learner is doing. Children see their own page in simple words.
/// Teachers open it for a child in their class, with [targetUid], and see the
/// CEFR level, exact scores and dates.
class ProgressReportPage extends StatefulWidget {
  const ProgressReportPage({
    super.key,
    this.targetUid,
    this.targetName,
    this.showBack = true,
  });
  final String? targetUid;
  final String? targetName;
  final bool showBack;

  @override
  State<ProgressReportPage> createState() => _ProgressReportPageState();
}

class _ProgressReportPageState extends State<ProgressReportPage> {
  bool get _forTeacher => widget.targetUid != null;

  /// Oldest first.
  List<PlayedRound>? _rounds;
  Map<String, dynamic> _student = const {};
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _rounds = null;
      _failed = false;
    });
    final uid = widget.targetUid ?? UserSession.uid;
    if (uid == null) return setState(() => _rounds = const []);
    try {
      final doc = FirebaseFirestore.instance.collection('users').doc(uid);
      if (_forTeacher) _student = (await doc.get()).data() ?? const {};
      final docs =
          await doc
              .collection('progress')
              .orderBy('timestamp', descending: true)
              .limit(200)
              .get();
      final rounds =
          docs.docs.reversed
              .map((d) => PlayedRound.from(d.data()))
              .nonNulls
              .toList();
      if (mounted) setState(() => _rounds = rounds);
    } catch (e) {
      debugPrint('ProgressReportPage: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBg,
    appBar: PageHeader(
      _forTeacher ? (widget.targetName ?? 'Student') : 'My progress',
      showBack: widget.showBack,
      trailing: RoundIconButton(
        Icons.refresh_rounded,
        label: 'Load again',
        onTap: _load,
      ),
    ),
    body:
        _forTeacher
            ? TeacherReport(
              name: widget.targetName ?? 'This student',
              level: _student['cefrLevel'] as String? ?? 'A1',
              rounds: _rounds,
              onRetry: _failed ? _load : null,
            )
            : ChildReport(rounds: _rounds, onRetry: _failed ? _load : null),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(30),
    child: Center(
      child: SizedBox.square(
        dimension: 36,
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 4,
        ),
      ),
    ),
  );
}

class _Offline extends StatelessWidget {
  const _Offline(this.onRetry);
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const NoteBox.problem(
        'The list of games could not be loaded. Check your internet '
        'connection.',
      ),
      const SizedBox(height: 12),
      AppButton.outline(
        'Try again',
        icon: Icons.refresh_rounded,
        onTap: onRetry,
      ),
    ],
  );
}

/// The page a child sees.
class ChildReport extends StatelessWidget {
  const ChildReport({super.key, required this.rounds, this.onRetry});

  /// Oldest first. Null while they are loading.
  final List<PlayedRound>? rounds;

  /// Set when loading failed.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    context.watch<UserSession>();
    final progress = context.watch<UserProgressManager>();
    final rounds = this.rounds;
    final level = UserSession.cefrLevel;
    final next = UserSession.getNextCefrLevel();
    final top = next == level;
    final weakest =
        SkillCategory.values
            .where((s) => !progress.isCategoryLeveledUp(s))
            .toList()
          ..sort(
            (a, b) =>
                progress.getCategoryAttempts(a) -
                progress.getCategoryAttempts(b),
          );
    return PageScroll(
      children: [
        AppCard(
          color: levelColor(level),
          child: Column(
            children: [
              Text('You are on', style: AppText.body(18, w: FontWeight.w700)),
              Text(levelName(level), style: AppText.head(48)),
              const SizedBox(height: 6),
              Text(
                top
                    ? 'That is the highest level. Wow!'
                    : 'Fill all five bars up to the line and you move up to '
                        '${levelName(next)}!',
                textAlign: TextAlign.center,
                style: AppText.body(18, w: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, skill) in SkillCategory.values.indexed) ...[
                if (i > 0) const SizedBox(height: 16),
                SkillBar(
                  label: skill.savedName,
                  color: skillColor(skill),
                  percent: progress.getCategoryAccuracy(skill).round(),
                  played: progress.getCategoryAttempts(skill) > 0,
                ),
              ],
            ],
          ),
        ),
        if (weakest.isNotEmpty) ...[
          const SizedBox(height: 26),
          const SectionTitle('Play these next'),
          for (final skill in weakest.take(3)) ...[
            _NextGame(skill),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 20),
        if (onRetry case final retry?)
          _Offline(retry)
        else if (rounds == null)
          const _Waiting()
        else if (rounds.isEmpty)
          FloSays(
            child: Text(
              'Finish a game and your stars will show up here!',
              textAlign: TextAlign.center,
              style: AppText.body(19, w: FontWeight.w800),
            ),
          )
        else ...[
          const SectionTitle('This week'),
          WeekTiles(rounds),
          const SizedBox(height: 26),
          const SectionTitle('Your feedback'),
          FeedbackCard(rounds),
          const SizedBox(height: 26),
          const SectionTitle('Your last games'),
          AppCard(child: ScoreBars(rounds)),
          const SizedBox(height: 26),
          const SectionTitle(
            'Your scores over time',
            note: 'The dotted line is the pass mark',
          ),
          ScoreCharts(rounds),
          if (rounds.any((r) => r.wpm > 0)) ...[
            const SizedBox(height: 14),
            const SectionTitle(
              'Your reading speed',
              note: 'How many words you read in a minute',
            ),
            SpeedChart(rounds),
          ],
          const SizedBox(height: 26),
          const SectionTitle('Your levels'),
          LevelPath(rounds, level: level),
          const SizedBox(height: 26),
          const SectionTitle('Every game you played'),
          RoundList(rounds),
        ],
        const SizedBox(height: 26),
        NoteBox(
          '$level is a CEFR level. ${levelMeaning(level)}. '
          'Each skill shows the average score of the last '
          '${UserProgressManager.recentRounds} rounds on this level.',
          title: 'For grown-ups',
          icon: Icons.family_restroom_rounded,
          color: AppColors.surface,
          fine: true,
        ),
      ],
    );
  }
}

/// The page a teacher sees for one child.
class TeacherReport extends StatelessWidget {
  const TeacherReport({
    super.key,
    required this.name,
    required this.level,
    required this.rounds,
    this.onRetry,
  });
  final String name;
  final String level;

  /// Oldest first. Null while they are loading.
  final List<PlayedRound>? rounds;

  /// Set when loading failed.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (onRetry case final retry?) {
      return PageScroll(max: 520, children: [_Offline(retry)]);
    }
    final rounds = this.rounds;
    if (rounds == null) return const _Waiting();
    final skills = skillScores(rounds, level);
    final ready = skills.values.where((s) => s.ready).length;
    final toDo = [
      for (final e in skills.entries)
        if (!e.value.ready) e,
    ];
    final last = rounds.isEmpty ? null : rounds.last.time;
    return PageScroll(
      max: 1000,
      children: [
        AppCard(
          color: levelColor(level),
          child: Wrap(
            spacing: 28,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(levelName(level), style: AppText.head(34)),
                  Text(
                    levelMeaning(level),
                    style: AppText.fine(16, color: AppColors.ink),
                  ),
                ],
              ),
              AppTag('$ready of 5 skills ready', color: AppColors.surface),
              if (last != null)
                AppTag(
                  'Last played ${shortDate(last)}',
                  color: AppColors.surface,
                ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        if (rounds.isEmpty)
          NoteBox(
            '$name has not finished a round yet. Scores appear here after '
            'the first one.',
          )
        else ...[
          const SectionTitle('Skills on this level'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e) in skills.entries.indexed) ...[
                  if (i > 0) const SizedBox(height: 16),
                  SkillBar(
                    label: e.key.savedName,
                    color: skillColor(e.key),
                    percent: e.value.percent,
                    played: e.value.rounds > 0,
                    note:
                        e.value.rounds == 0
                            ? null
                            : e.value.rounds == 1
                            ? '1 round'
                            : '${e.value.rounds} rounds',
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Average of the last ${UserProgressManager.recentRounds} '
                  'rounds. $name moves up when all five skills reach '
                  '${UserProgressManager.passMark}%.',
                  style: AppText.fine(14),
                ),
              ],
            ),
          ),
          if (toDo.isNotEmpty) ...[
            const SizedBox(height: 26),
            const SectionTitle('What to practise next'),
            AppCard(
              color: AppColors.sunLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in toDo)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${e.key.savedName}: ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text:
                                  e.value.rounds == 0
                                      ? 'not played yet. '
                                      : '${e.value.percent}% so far. ',
                            ),
                            TextSpan(
                              text:
                                  'Try ${_gamesFor(e.key).map((g) => '“${g.title}”').join(' or ')}.',
                            ),
                          ],
                          style: AppText.fine(16, color: AppColors.ink),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 26),
          const SectionTitle('This week'),
          WeekTiles(rounds),
          const SizedBox(height: 26),
          const SectionTitle('Feedback'),
          FeedbackCard(rounds, name: name),
          const SizedBox(height: 26),
          const SectionTitle('Latest scores'),
          AppCard(child: ScoreBars(rounds)),
          const SizedBox(height: 26),
          const SectionTitle(
            'Scores over time',
            note: 'The dotted line is the pass mark',
          ),
          ScoreCharts(rounds),
          if (rounds.any((r) => r.wpm > 0)) ...[
            const SizedBox(height: 14),
            const SectionTitle('Reading speed', note: 'Words per minute'),
            SpeedChart(rounds),
          ],
          const SizedBox(height: 26),
          const SectionTitle('Levels'),
          LevelPath(rounds, level: level),
          const SizedBox(height: 26),
          const SectionTitle('Every round'),
          RoundList(rounds),
        ],
      ],
    );
  }

  static Iterable<ActivityInfo> _gamesFor(SkillCategory skill) => Activities.all
      .where((a) => a.skill == skill && a != Activities.wordOfTheDay)
      .take(2);
}

/// A button for a game that trains [skill].
class _NextGame extends StatelessWidget {
  const _NextGame(this.skill);
  final SkillCategory skill;

  @override
  Widget build(BuildContext context) {
    final progress = UserProgressManager();
    final games =
        Activities.all
            .where((a) => a.skill == skill && a != Activities.wordOfTheDay)
            .toList()
          ..sort(
            (a, b) =>
                progress.getCompletionCount(a.savedName) -
                progress.getCompletionCount(b.savedName),
          );
    final game = games.first;
    return AppCard(
      color: game.color,
      label: 'Play ${game.title}',
      padding: const EdgeInsets.all(12),
      onTap: () => openActivity(context, game),
      child: Row(
        children: [
          Picture(game.picture, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(game.title, style: AppText.head(20)),
                Text(
                  'Good for: ${skill.savedName.toLowerCase()}',
                  style: AppText.body(16),
                ),
              ],
            ),
          ),
          const Icon(Icons.play_circle_fill_rounded, size: 36),
        ],
      ),
    );
  }
}
