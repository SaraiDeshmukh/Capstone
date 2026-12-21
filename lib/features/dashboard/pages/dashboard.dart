import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/core/local/progressmanager.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/assessment/pages/assessmentpage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';
import '../../../core/services/daily_goal_service.dart';
import '../../../core/services/class_code_service.dart';
import '../../../core/utils/links.dart';
import '../../activity/pages/activitiespage.dart';
import '../../educator/pages/educator_dashboard.dart';
import '../../progress/pages/progress_report.dart';
import '../../settings/pages/settings_page.dart';

class LearningDashboard extends StatefulWidget {
  const LearningDashboard({super.key});
  @override
  State<LearningDashboard> createState() => _LearningDashboardState();
}

class _LearningDashboardState extends State<LearningDashboard>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  bool _sessionReady = false;
  int  _streak       = 0;
  bool _streakAlive  = true;
  DailyGoalState? _goalState;
  bool _showCelebration = false;

  /// Assumed done until loaded, so the card doesn't flash up for others.
  bool _assessmentDone = true;

  late AnimationController _bannerCtrl;
  late Animation<Offset>   _bannerSlide;

  int _selectedNavIndex = 0;

  static const _cefrLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  static const _cefrNames  = {
    'A1': 'Beginner',     'A2': 'Elementary',
    'B1': 'Intermediate', 'B2': 'Upper-Inter.',
    'C1': 'Advanced',     'C2': 'Mastery',
  };

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 600))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);

    _bannerCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 450));
    _bannerSlide = Tween<Offset>(begin: const Offset(0, -1.4), end: Offset.zero)
        .animate(CurvedAnimation(parent: _bannerCtrl, curve: Curves.elasticOut));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }
      // Load persisted XP results so the counter is accurate from first render
      await UserProgressManager().loadResultsFromPrefs();
      if (!mounted) return;
      context.read<UserSession>().init().then((_) {
        if (mounted) setState(() => _sessionReady = true);
      });
    });

    _updateStreak();
    _refreshGoal();
    _loadAssessmentDone();
  }

  Future<void> _loadAssessmentDone() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _assessmentDone =
        prefs.getBool('assessmentCompleted') ?? false);
  }

  Future<void> _openAssessment() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const UnifiedAssessmentStepper()));
    await _loadAssessmentDone();
  }

  Future<void> _updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final now   = DateTime.now();
    final todayStr = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final lastStr     = prefs.getString('readingStreakDate');
    final savedStreak = prefs.getInt('readingStreak') ?? 0;

    int newStreak; bool alive;
    if (lastStr == null) {
      newStreak = 1; alive = true;
    } else if (lastStr == todayStr) {
      newStreak = savedStreak; alive = true;
    } else {
      final last = DateTime.parse(lastStr);
      final gap  = DateTime(now.year, now.month, now.day)
          .difference(DateTime(last.year, last.month, last.day)).inDays;
      if (gap == 1) { newStreak = savedStreak + 1; alive = true; }
      else          { newStreak = 1; alive = false; }
    }

    await prefs.setString('readingStreakDate', todayStr);
    await prefs.setInt('readingStreak', newStreak);
    if (mounted) setState(() { _streak = newStreak; _streakAlive = alive; });
  }

  Future<void> _refreshGoal() async {
    final state = await DailyGoalService.loadState();
    if (!mounted) return;
    final wasDone = _goalState?.isComplete ?? false;
    setState(() => _goalState = state);
    if (state.isComplete && !state.celebrated && !wasDone) _triggerCelebration();
  }

  Future<void> _triggerCelebration() async {
    await DailyGoalService.markCelebrated();
    if (!mounted) return;
    setState(() => _showCelebration = true);
    _bannerCtrl.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 3600));
    if (!mounted) return;
    await _bannerCtrl.reverse();
    if (mounted) setState(() => _showCelebration = false);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();

    if (!_sessionReady) {
      return const Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(child: CircularProgressIndicator(
            color: AppColors.primary, strokeWidth: 3)),
      );
    }
    if (UserSession.role == 'teacher') return const EducatorDashboard();

    final name  = session.name.isNotEmpty ? session.name : 'Learner';
    final level = UserSession.cefrLevel;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      extendBody: true,
      bottomNavigationBar: _buildBottomNav(),
      body: Stack(children: [
        FadeTransition(
          opacity: _fadeAnim,
          child: DotGridBackground(
            child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // ── Hero header ────────────────────────────────────────────────
              _buildHeader(name, level),

              // ── Body content ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  if (!_assessmentDone) ...[
                    _buildAssessmentPrompt(),
                    const SizedBox(height: 16),
                  ],

                  // Streak + XP row
                  _buildStreakAndXpRow(),
                  const SizedBox(height: 16),

                  // Daily Goal
                  _buildGoalCard(),
                  const SizedBox(height: 28),

                  // Section: Jump in
                  _sectionLabel('Jump right in'),
                  const SizedBox(height: 14),

                  // 2-column quick-launch grid
                  _buildActivityGrid(),
                  const SizedBox(height: 28),

                  // Class section
                  _buildClassSection(),

                  const SizedBox(height: 16),

                  // Tip card
                  _buildTipCard(),
                  const SizedBox(height: 24),

                  // ── How ReadFlow Works button ─────────────────────────────
                  _buildHowItWorksBtn(),
                  const SizedBox(height: 110),
                ]),
              ),
            ]),
          ),
        ),
      ),
        if (_showCelebration) _buildCelebrationOverlay(),
      ]),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // HERO HEADER — plain white style matching Lovable design
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildHeader(String name, String level) {
    final xp = context.watch<UserProgressManager>()
        .results
        .fold<int>(0, (s, r) => s + r.pointsScored);

    return Container(
      color: AppColors.pageBg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          // ── Top bar ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              // Back pill — ink border + pop shadow
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: AppShadows.pop,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.arrow_back_ios_new,
                        size: 12, color: AppColors.ink),
                    const SizedBox(width: 4),
                    Text('Back',
                        style: AppText.body(12,
                            color: AppColors.ink, w: FontWeight.w700)),
                  ]),
                ),
              ),

              // Centered Fraunces title
              Expanded(
                child: Center(
                  child: Text('Learning Dashboard',
                      style: AppText.head(18, color: AppColors.ink)),
                ),
              ),

              // Streak badge — sun bg + flame + ink border + pop shadow
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsPage())),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.sun,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: AppShadows.pop,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.local_fire_department_rounded,
                        size: 14, color: AppColors.berry),
                    const SizedBox(width: 4),
                    Text(_streak.toString(),
                        style: AppText.head(12, color: AppColors.ink,
                            w: FontWeight.w800)),
                  ]),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // ── Greeting card — card-pop style ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl2),
                border: Border.all(color: AppColors.ink, width: 2),
                boxShadow: AppShadows.popLg,
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                // Mascot in cream-soft box
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.creamSoft,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: AppShadows.pop,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Image.asset('assets/thereadflowlogo.png',
                        width: 56, height: 56, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('WELCOME BACK',
                        style: AppText.body(10,
                            color: AppColors.inkMuted, w: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text('Hi, $name! ',
                          style: AppText.head(20, color: AppColors.ink,
                              w: FontWeight.w800)),
                      const Text('👋', style: TextStyle(fontSize: 18)),
                    ]),
                    const SizedBox(height: 2),
                    Text('What would you like to do today?',
                        style: AppText.body(12, color: AppColors.inkSub)),
                    const SizedBox(height: 10),
                    // ── XP counter ──────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.sun,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                        boxShadow: AppShadows.pop,
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Text('⚡',
                            style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text('$xp XP',
                            style: AppText.head(12,
                                color: AppColors.ink, w: FontWeight.w800)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(width: 12),
                // ── CEFR level — large display on the right ────────────────
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: AppColors.ink, width: 2),
                        boxShadow: AppShadows.popLg,
                      ),
                      child: Text(level,
                          style: AppText.head(34,
                              color: Colors.white, w: FontWeight.w800)),
                    ),
                    const SizedBox(height: 5),
                    Text(_cefrNames[level] ?? '',
                        style: AppText.body(10,
                            color: AppColors.inkSub, w: FontWeight.w600)),
                  ],
                ),
              ]),
            ),
          ),

          const SizedBox(height: 4),

          // ── Ink divider ───────────────────────────────────────────────────
          Container(height: 2, color: AppColors.ink),
        ]),
      ),
    );
  }

  // ignore: unused_element
  Widget _statPill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(label, style: AppText.head(10, color: fg)),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // STREAK + XP ROW
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildAssessmentPrompt() {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const AppIconBox(Icons.assignment_rounded, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Find your reading level', style: AppText.head(18)),
              const SizedBox(height: 4),
              Text(
                'Take the quick assessment to make sure your activities are just right for you.',
                style: AppText.body(14, color: AppColors.inkSub),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        AppPrimaryBtn(
          label: 'Start',
          icon: Icons.arrow_forward_rounded,
          onTap: _openAssessment,
        ),
      ]),
    );
  }

  Widget _buildStreakAndXpRow() {
    final now = DateTime.now();
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final labels = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return dayLetters[d.weekday - 1];
    });
    final filled = List.generate(7, (i) {
      final daysAgo = 6 - i;
      if (!_streakAlive) return false;
      return daysAgo < _streak;
    });

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl2),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: AppShadows.popLg,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Top row: fire + streak count
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.streakOrange.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              _streakAlive
                  ? Icons.local_fire_department_rounded
                  : Icons.water_drop_rounded,
              color: AppColors.streakOrange,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, children: [
            Text('$_streak Day${_streak == 1 ? '' : 's'}',
                style: AppText.head(22, color: AppColors.streakOrange)),
            Text('streak',
                style: AppText.body(12, color: AppColors.inkSub)),
          ]),
          const Spacer(),
          // Day bubbles
          Row(mainAxisSize: MainAxisSize.min,
            children: List.generate(7, (i) {
              final isToday = i == 6;
              final active  = filled[i];
              return Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(labels[i],
                      style: AppText.body(9, color: AppColors.inkMuted)),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.elasticOut,
                    width: 28, height: 24,
                    decoration: BoxDecoration(
                      gradient: active ? const LinearGradient(
                        colors: [Color(0xFFFF9A52), Color(0xFFFF7A2F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ) : null,
                      color: !active ? (isToday
                          ? AppColors.streakOrange.withOpacity(0.12)
                          : AppColors.borderLight) : null,
                      borderRadius: BorderRadius.circular(7),
                      border: isToday && !active
                          ? Border.all(
                              color: AppColors.streakOrange.withOpacity(0.45),
                              width: 1.5)
                          : null,
                      boxShadow: active
                          ? AppShadows.glowSoft(AppColors.streakOrange)
                          : null,
                    ),
                    child: active
                        ? const Center(child: Icon(Icons.check_rounded,
                            color: Colors.white, size: 13))
                        : null,
                  ),
                ]),
              );
            }),
          ),
        ]),
      ]),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // DAILY GOAL CARD
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildGoalCard() {
    final goal = _goalState;
    if (goal == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl2),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: AppShadows.popLg,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header row
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppGradients.purple,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              boxShadow: AppShadows.glowSoft(AppColors.purple),
            ),
            child: const Icon(Icons.flag_rounded, size: 14, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text('Daily Goal', style: AppText.head(15, color: AppColors.ink)),
          const Spacer(),
          _levelChip('Easy', GoalDifficulty.easy,   goal.difficulty),
          const SizedBox(width: 5),
          _levelChip('Med',  GoalDifficulty.medium, goal.difficulty),
          const SizedBox(width: 5),
          _levelChip('Hard', GoalDifficulty.hard,   goal.difficulty),
        ]),

        const SizedBox(height: 18),

        _goalProgressRow(
          icon: Icons.gamepad_rounded,
          label: '${goal.activitiesCompleted} / ${goal.target.activities} activities',
          fraction: goal.activityFraction,
          color: AppColors.purple,
          done: goal.activitiesDone,
        ),
        const SizedBox(height: 14),
        _goalProgressRow(
          icon: Icons.menu_book_rounded,
          label: '${goal.readingSeconds ~/ 60} / ${goal.target.readingMinutes} min reading',
          fraction: goal.readingFraction,
          color: AppColors.teal,
          done: goal.readingDone,
        ),

        if (goal.isComplete) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2DD36F), Color(0xFF1FAD57)],
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: AppShadows.glowSoft(AppColors.success),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.celebration_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text('Goal complete! See you tomorrow',
                  style: AppText.head(13, color: Colors.white)),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _levelChip(String label, GoalDifficulty value, GoalDifficulty current) {
    final isSelected = value == current;
    return GestureDetector(
      onTap: () async {
        await DailyGoalService.setDifficulty(value);
        _refreshGoal();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          gradient: isSelected ? AppGradients.purple : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
              color: isSelected ? Colors.transparent : AppColors.border,
              width: 1.3),
        ),
        child: Text(label,
            style: AppText.body(11,
                color: isSelected ? Colors.white : AppColors.inkSub,
                w: FontWeight.w600)),
      ),
    );
  }

  Widget _goalProgressRow({
    required IconData icon,
    required String label,
    required double fraction,
    required Color  color,
    required bool   done,
  }) {
    return Row(children: [
      Icon(icon, color: color, size: 17),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(label,
                style: AppText.body(12,
                    color: done ? color : AppColors.inkSub,
                    w: done ? FontWeight.w600 : FontWeight.w400)),
          ),
          if (done) Icon(Icons.check_circle_rounded, color: color, size: 15),
        ]),
        const SizedBox(height: 5),
        AppProgressBar(
          fraction: fraction,
          color: color,
          bgColor: AppColors.borderLight,
          height: 8,
          showGlow: done,
        ),
      ])),
    ]);
  }

  // ════════════════════════════════════════════════════════════════════════════
  // SECTION LABEL
  // ════════════════════════════════════════════════════════════════════════════

  Widget _sectionLabel(String text) {
    return Row(children: [
      Text(text, style: AppText.head(17, color: AppColors.ink)),
      const Spacer(),
    ]);
  }

  // ════════════════════════════════════════════════════════════════════════════
  // ACTIVITY GRID (2-column quick-launch)
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildActivityGrid() {
    return Column(children: [
      // Activities button — yellow
      _dashboardBtn(
        icon: Icons.gamepad_rounded,
        title: 'Go to Activities',
        subtitle: 'Explore reading games & challenges',
        bgColor: AppColors.rfYellow,
        fgColor: AppColors.rfInk,
        badge: '3 new',
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ActivitiesPage())),
      ),
      const SizedBox(height: 12),
      // Progress Report button — salmon/pink
      _dashboardBtn(
        icon: Icons.bar_chart_rounded,
        title: 'View Progress Report',
        subtitle: 'See how much you\'ve improved!',
        bgColor: AppColors.rfSalmon,
        fgColor: Colors.white,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProgressReportPage())),
      ),
      const SizedBox(height: 12),
      // Assessment button — green
      _dashboardBtn(
        icon: Icons.assignment_rounded,
        title: 'Take CEFR Assessment',
        subtitle: 'Check your current reading level',
        bgColor: AppColors.rfGreen,
        fgColor: Colors.white,
        badge: '≈ 8 min',
        onTap: _openAssessment,
      ),
    ]);
  }

  Widget _dashboardBtn({
    required IconData icon,
    required String   title,
    required String   subtitle,
    required Color    bgColor,
    required Color    fgColor,
    String?           badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.xl2),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: AppShadows.popLg,
        ),
        child: Row(children: [
          // Icon box — card bg + ink border + pop shadow
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child: Icon(icon, color: AppColors.ink, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(title,
                    style: AppText.head(18, color: AppColors.ink,
                        w: FontWeight.w800)),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.ink, width: 1.5),
                  ),
                  child: Text(badge,
                      style: AppText.body(10, color: AppColors.ink,
                          w: FontWeight.w700)),
                ),
              ],
            ]),
            const SizedBox(height: 3),
            Text(subtitle,
                style: AppText.body(12,
                    color: AppColors.ink.withOpacity(0.70))),
          ])),
          const SizedBox(width: 10),
          // Arrow circle — card bg + ink border + pop shadow
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child: const Icon(Icons.arrow_forward_rounded,
                color: AppColors.ink, size: 18),
          ),
        ]),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // HOW READFLOW WORKS BUTTON
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildHowItWorksBtn() {
    return GestureDetector(
      onTap: () => openLink(howItWorksUrl),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.sun,
          borderRadius: BorderRadius.circular(AppRadius.xl2),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: AppShadows.popLg,
        ),
        child: Row(children: [
          // Icon box
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                color: AppColors.ink, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('How ReadFlow Works!',
                  style: AppText.head(17,
                      color: AppColors.ink, w: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('See the research behind your journey',
                  style: AppText.body(12,
                      color: AppColors.ink.withOpacity(0.70))),
            ]),
          ),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child: const Icon(Icons.open_in_new_rounded,
                color: AppColors.ink, size: 16),
          ),
        ]),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // TIP CARD
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF8E1), Color(0xFFFFF3CC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: AppColors.amber.withOpacity(0.30), width: 1.2),
        boxShadow: AppShadows.glowSoft(AppColors.amber),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: AppGradients.amber,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.glowSoft(AppColors.amber),
          ),
          child: const Icon(Icons.tips_and_updates_rounded,
              color: Colors.white, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Daily Tip',
              style: AppText.head(12, color: AppColors.amber)),
          const SizedBox(height: 3),
          Text('Reading aloud for just 10 minutes a day builds fluency fast!',
              style: AppText.body(13, color: AppColors.inkSub)),
        ])),
      ]),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // BOTTOM NAV — Duolingo-style pill indicator
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pageBg,
        border: const Border(top: BorderSide(color: AppColors.ink, width: 2)),
        boxShadow: AppShadows.bottomNav,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded,       Icons.home_outlined,        'Home'),
              _navItem(1, Icons.gamepad_rounded,    Icons.gamepad_outlined,     'Activities',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ActivitiesPage()))),
              _navItem(2, Icons.bar_chart_rounded,  Icons.bar_chart_outlined,   'Progress',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProgressReportPage()))),
              _navItem(3, Icons.emoji_events_rounded, Icons.emoji_events_outlined, 'Badges'),
              _navItem(4, Icons.person_rounded,     Icons.person_outline_rounded, 'Profile',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label, {
    VoidCallback? onTap,
  }) {
    final active = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedNavIndex = index);
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: active ? 14 : 8,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.purpleLight : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            active ? activeIcon : inactiveIcon,
            size: 22,
            color: active ? AppColors.purple : AppColors.inkMuted,
          ),
          if (active) ...[
            const SizedBox(width: 6),
            Text(label,
                style: AppText.head(12, color: AppColors.purple)),
          ],
        ]),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // CLASS SECTION
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildClassSection() {
    final role      = UserSession.role;
    final classCode = UserSession.classCode;
    if (role == 'teacher') return _educatorEntryCard(alreadyTeacher: true);
    if (classCode != null && classCode.isNotEmpty) return _joinedClassCard(classCode);
    return _joinClassCard();
  }

  Widget _joinedClassCard(String code) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.purple.withOpacity(0.22), width: 1.3),
        boxShadow: AppShadows.card,
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: AppGradients.purple,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Enrolled in a class',
              style: AppText.head(13, color: AppColors.purple)),
          Text('Code: $code',
              style: AppText.body(12, color: AppColors.inkSub)),
        ])),
        GestureDetector(
          onTap: _leaveClass,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text('Leave',
                style: AppText.body(12, color: AppColors.error,
                    w: FontWeight.w600)),
          ),
        ),
      ]),
    );
  }

  Widget _joinClassCard() {
    return GestureDetector(
      onTap: _showJoinClassSheet,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border, width: 1.3),
          boxShadow: AppShadows.card,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppGradients.teal,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.group_add_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Join a Class', style: AppText.head(13)),
            Text('Enter your teacher\'s code.',
                style: AppText.body(12, color: AppColors.inkSub)),
          ])),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: const Icon(Icons.chevron_right_rounded,
                color: AppColors.inkMuted, size: 18),
          ),
        ]),
      ),
    );
  }

  Widget _educatorEntryCard({required bool alreadyTeacher}) {
    return GestureDetector(
      onTap: () async {
        if (!alreadyTeacher) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg)),
              title: Text('Switch to Teacher Mode?',
                  style: AppText.head(18)),
              content: Text(
                  'This will create a class code you can share with your students.',
                  style: AppText.body(14, color: AppColors.inkSub)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('Cancel',
                        style: AppText.body(14, color: AppColors.inkSub))),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm)),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Yes, switch')),
              ],
            ),
          );
          if (confirm != true) return;
        }
        if (!mounted) return;
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const EducatorDashboard()));
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppGradients.hero,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.glowSoft(AppColors.purple),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.school_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              alreadyTeacher ? 'Educator Dashboard' : 'Switch to Teacher Mode',
              style: AppText.head(14, color: Colors.white),
            ),
            Text(
              alreadyTeacher
                  ? 'View your class and student progress'
                  : 'Get a class code and track your students',
              style: AppText.body(12, color: Colors.white.withOpacity(0.80)),
            ),
          ])),
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white70, size: 20),
        ]),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // JOIN / LEAVE CLASS
  // ════════════════════════════════════════════════════════════════════════════

  void _showJoinClassSheet() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.pageBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: AppShadows.float,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              )),
              const SizedBox(height: 20),
              Text('Join a Class 🏫', style: AppText.head(22)),
              const SizedBox(height: 6),
              Text('Ask your teacher for their 6-letter class code.',
                  style: AppText.body(14, color: AppColors.inkSub)),
              const SizedBox(height: 20),
              TextField(
                controller: ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 30, fontWeight: FontWeight.w800,
                    letterSpacing: 8, color: AppColors.purple),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'ABC123',
                  hintStyle: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 8,
                      color: AppColors.inkMuted.withOpacity(0.4)),
                  filled: true,
                  fillColor: AppColors.purpleLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(
                        color: AppColors.purple, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AppPrimaryBtn(
                label: 'Join Class',
                onTap: () async {
                  final code = ctrl.text.trim().toUpperCase();
                  if (code.length < 4) return;
                  final uid = FirebaseAuth.instance.currentUser?.uid;
                  if (uid == null) return;
                  Navigator.pop(ctx);
                  final ok = await ClassCodeService.joinClass(uid, code);
                  if (!mounted) return;
                  if (ok) {
                    UserSession.setClassCodeLocal(code);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Successfully joined the class!')));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Code not found. Check with your teacher.'),
                      backgroundColor: AppColors.error,
                    ));
                  }
                },
                gradient: AppGradients.purple,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _leaveClass() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Leave class?', style: AppText.head(18)),
        content: Text(
            'Your progress will stay, but your teacher won\'t see updates.',
            style: AppText.body(14, color: AppColors.inkSub)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: AppText.body(14, color: AppColors.inkSub))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Leave',
                style: AppText.body(14, color: AppColors.error,
                    w: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ClassCodeService.leaveClass(uid);
    if (mounted) { UserSession.setClassCodeLocal(null); setState(() {}); }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // CELEBRATION OVERLAY
  // ════════════════════════════════════════════════════════════════════════════

  Widget _buildCelebrationOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(children: [
          Lottie.asset('assets/confetti.json', repeat: false, fit: BoxFit.cover),
          SlideTransition(
            position: _bannerSlide,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppGradients.lime,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.glowSoft(AppColors.lime),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.celebration_rounded,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Text('Daily goal complete!',
                        style: AppText.head(15, color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// (Wave clipper kept for backward compat — no longer used in dashboard header)
