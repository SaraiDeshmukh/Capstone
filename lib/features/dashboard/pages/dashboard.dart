import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/assessment/pages/assessmentpage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';
import '../../../shared/widgets/rf_dashboard_button.dart';
import '../../../shared/widgets/streak_plant.dart';
import '../../../core/services/daily_goal_service.dart';
import '../../../core/services/class_code_service.dart';
import '../../activity/pages/activitiespage.dart';
import '../../educator/pages/educator_dashboard.dart';
import '../../progress/pages/progress_report.dart';

class LearningDashboard extends StatefulWidget {
  const LearningDashboard({super.key});
  @override
  State<LearningDashboard> createState() => _LearningDashboardState();
}

class _LearningDashboardState extends State<LearningDashboard>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  // ── Session readiness ─────────────────────────────────────────────────────
  // Stays false until UserSession.init() completes and we have a confirmed
  // role from Firestore.  Prevents routing to EducatorDashboard based on a
  // stale in-memory role left over from a previous login.
  bool _sessionReady = false;

  // ── Streak state ─────────────────────────────────────────────────────────
  int  _streak      = 0;
  bool _streakAlive = true;

  // ── Daily goal state ──────────────────────────────────────────────────────
  DailyGoalState? _goalState;

  // ── Celebration overlay ───────────────────────────────────────────────────
  bool _showCelebration = false;
  late AnimationController _bannerCtrl;
  late Animation<Offset>   _bannerSlide;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _bannerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _bannerSlide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _bannerCtrl, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }
      // Wait for init() to finish before deciding which view to show.
      // This prevents using a stale in-memory role from a previous session.
      context.read<UserSession>().init().then((_) {
        if (mounted) setState(() => _sessionReady = true);
      });
    });

    _updateStreak();
    _refreshGoal();
  }

  /// Reads and updates the daily reading streak in SharedPreferences.
  /// Rules:
  ///   same day   → keep current streak (already counted today)
  ///   yesterday  → increment streak, plant stays alive
  ///   older      → reset streak to 1, plant is dead/wilted
  Future<void> _updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final now   = DateTime.now();
    final todayStr = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final lastStr    = prefs.getString('readingStreakDate');
    final savedStreak = prefs.getInt('readingStreak') ?? 0;

    int  newStreak;
    bool alive;

    if (lastStr == null) {
      // First ever launch
      newStreak = 1;
      alive     = true;
    } else if (lastStr == todayStr) {
      // Already visited today — keep everything
      newStreak = savedStreak;
      alive     = true;
    } else {
      final last     = DateTime.parse(lastStr);
      final lastOnly = DateTime(last.year, last.month, last.day);
      final nowOnly  = DateTime(now.year,  now.month,  now.day);
      final gap      = nowOnly.difference(lastOnly).inDays;

      if (gap == 1) {
        newStreak = savedStreak + 1;
        alive     = true;
      } else {
        // Missed one or more days
        newStreak = 1;
        alive     = false;
      }
    }

    await prefs.setString('readingStreakDate', todayStr);
    await prefs.setInt('readingStreak', newStreak);

    if (mounted) {
      setState(() {
        _streak      = newStreak;
        _streakAlive = alive;
      });
    }
  }

  // ── Daily goal ───────────────────────────────────────────────────────────

  Future<void> _refreshGoal() async {
    final state = await DailyGoalService.loadState();
    if (!mounted) return;
    final wasDone = _goalState?.isComplete ?? false;
    setState(() => _goalState = state);
    // Fire celebration only the first time the goal is completed today.
    if (state.isComplete && !state.celebrated && !wasDone) {
      _triggerCelebration();
    }
  }

  Future<void> _triggerCelebration() async {
    await DailyGoalService.markCelebrated();
    if (!mounted) return;
    setState(() => _showCelebration = true);
    _bannerCtrl.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;
    await _bannerCtrl.reverse();
    if (mounted) setState(() => _showCelebration = false);
  }

  // ── Streak plant card ────────────────────────────────────────────────────
  Widget _buildStreakCard() {
    final String headline;
    final String subline;
    final Color  bg;
    final Color  border;

    if (!_streakAlive) {
      headline = 'Plant needs water! 💧';
      subline  = 'You missed a day. Come back tomorrow to revive it!';
      bg       = const Color(0xFFF5F5F5);
      border   = const Color(0xFFDDDDDD);
    } else if (_streak == 1) {
      headline = 'Day 1 — a new sprout! 🌱';
      subline  = 'Read every day and watch your plant grow.';
      bg       = const Color(0xFFE8F5E9);
      border   = const Color(0xFFA5D6A7);
    } else if (_streak < 5) {
      headline = '$_streak day streak!';
      subline  = 'Your plant is growing. Keep reading to add more leaves.';
      bg       = const Color(0xFFE8F5E9);
      border   = const Color(0xFF81C784);
    } else if (_streak < 10) {
      headline = '$_streak days in a row! 🌿';
      subline  = 'Impressive! Your plant is thriving.';
      bg       = const Color(0xFFE0F2F1);
      border   = const Color(0xFF4DB6AC);
    } else {
      headline = '$_streak day streak! 🏆';
      subline  = 'You\'re a reading champion. Don\'t stop now!';
      bg       = const Color(0xFFE8EAF6);
      border   = AppColors.purple;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: border, width: 1.4),
        boxShadow: AppShadows.soft,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        // Plant illustration
        StreakPlant(streak: _streak, isAlive: _streakAlive),

        const SizedBox(width: 18),

        // Text column
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Reading streak',
              style: AppText.body(12, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 4),
            Text(
              headline,
              style: AppText.head(16,
                  color: _streakAlive ? AppColors.ink : AppColors.inkSub),
            ),
            const SizedBox(height: 6),
            Text(
              subline,
              style: AppText.body(13, color: AppColors.inkSub, height: 1.45),
            ),
            if (_streak > 0 && _streakAlive) ...[
              const SizedBox(height: 10),
              // Mini leaf pip row — one pip per leaf grown (max 8)
              _leafPips(_streak.clamp(0, 8)),
            ],
          ]),
        ),
      ]),
    );
  }

  /// A row of small leaf-coloured dots, one per completed streak day.
  Widget _leafPips(int count) {
    return Row(
      children: List.generate(
        count,
        (i) => Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            color: i < count
                ? const Color(0xFF66BB6A)
                : const Color(0xFFDDDDDD),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();

    // Show a spinner until init() confirms the role from Firestore.
    // Without this guard, a stale in-memory role from the previous login
    // would incorrectly route a student to the educator dashboard.
    if (!_sessionReady) {
      return const Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(child: CircularProgressIndicator(color: AppColors.purple)),
      );
    }

    // Educators have a dedicated view — no activities, assessments, or personal
    // progress report.  Route them straight to EducatorDashboard.
    if (UserSession.role == 'teacher') {
      return const EducatorDashboard();
    }

    final name  = session.name.isNotEmpty ? session.name : 'Learner';
    final level = UserSession.cefrLevel;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Dashboard', style: AppText.head(18)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/');
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: AppShadows.soft,
                ),
                child: const Icon(Icons.logout_rounded, size: 18, color: AppColors.inkSub),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 4),

            // ── Greeting card ──────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: AppShadows.card,
              ),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hi, $name! 👋', style: AppText.head(24, color: AppColors.purple)),
                    const SizedBox(height: 6),
                    Text('What would you like to do today?',
                        style: AppText.body(14, color: AppColors.inkSub)),
                    const SizedBox(height: 14),
                    AppPill('Level $level', icon: Icons.military_tech_outlined),
                  ]),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Icon(Icons.auto_stories_rounded, color: AppColors.purple, size: 32),
                ),
              ]),
            ),

            const SizedBox(height: 20),

            // ── Streak plant card ──────────────────────────────────────────
            _buildStreakCard(),

            const SizedBox(height: 20),

            // ── Daily goal card ────────────────────────────────────────────
            _buildGoalCard(),

            const SizedBox(height: 28),
            Text('Jump right in', style: AppText.head(17)),
            const SizedBox(height: 14),

            // ── Nav cards ──────────────────────────────────────────────────
            RfDashboardButton(
              title:    'Activities',
              subtitle: 'Explore reading games and challenges',
              icon:     Icons.gamepad_outlined,
              gradient: const LinearGradient(
                colors: [Color(0xFF9B5DE5), Color(0xFF7C3AED)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ActivitiesPage())),
            ),
            const SizedBox(height: 14),
            RfDashboardButton(
              title:    'Progress Report',
              subtitle: 'See how much you have improved',
              icon:     Icons.bar_chart_rounded,
              gradient: const LinearGradient(
                colors: [Color(0xFF2EC4B6), Color(0xFF1DA79F)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ProgressReportPage())),
            ),
            const SizedBox(height: 14),
            RfDashboardButton(
              title:    'CEFR Assessment',
              subtitle: 'Check your current reading level',
              icon:     Icons.quiz_outlined,
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6BAE), Color(0xFFE0557A)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const UnifiedAssessmentStepper())),
            ),

            const SizedBox(height: 32),

            // ── Class / Educator section ───────────────────────────────────
            _buildClassSection(),

            const SizedBox(height: 32),

            // ── Quick tip ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.goldLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.gold.withOpacity(0.35), width: 1.2),
              ),
              child: Row(children: [
                const AppIconBox(Icons.tips_and_updates_rounded, color: AppColors.gold, size: 22, padding: 10),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Daily tip', style: AppText.head(13, color: AppColors.gold)),
                  const SizedBox(height: 3),
                  Text(
                    'Reading aloud for just 10 minutes a day builds fluency fast!',
                    style: AppText.body(13, color: AppColors.inkSub),
                  ),
                ])),
              ]),
            ),

            const SizedBox(height: 32),
          ]),
        ),
      ),
      // ── Celebration overlay ─────────────────────────────────────────────────
      if (_showCelebration) _buildCelebrationOverlay(),
    ],
    ),
  );
  }

  // ── Daily goal card ──────────────────────────────────────────────────────────
  Widget _buildGoalCard() {
    final goal = _goalState;
    if (goal == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.grey.withOpacity(0.18), width: 1.2),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row + difficulty chips
          Row(
            children: [
              const Icon(Icons.flag_rounded, size: 16, color: AppColors.purple),
              const SizedBox(width: 6),
              Text('Daily Goal', style: AppText.head(14, color: AppColors.purple)),
              const Spacer(),
              _levelChip('Easy', GoalDifficulty.easy,   goal.difficulty),
              const SizedBox(width: 4),
              _levelChip('Med',  GoalDifficulty.medium, goal.difficulty),
              const SizedBox(width: 4),
              _levelChip('Hard', GoalDifficulty.hard,   goal.difficulty),
            ],
          ),
          const SizedBox(height: 14),

          // Activities progress bar
          _progressRow(
            icon:     Icons.gamepad_outlined,
            label:    '${goal.activitiesCompleted} / ${goal.target.activities} activities',
            fraction: goal.activityFraction,
            color:    AppColors.purple,
            done:     goal.activitiesDone,
          ),
          const SizedBox(height: 10),

          // Reading time progress bar
          _progressRow(
            icon:     Icons.menu_book_rounded,
            label:    '${goal.readingSeconds ~/ 60} / ${goal.target.readingMinutes} min reading',
            fraction: goal.readingFraction,
            color:    const Color(0xFF2EC4B6),
            done:     goal.readingDone,
          ),

          if (goal.isComplete) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF4CAF50)),
                const SizedBox(width: 6),
                Text(
                  'Goal complete! See you tomorrow 🌟',
                  style: AppText.body(13, color: const Color(0xFF388E3C)),
                ),
              ],
            ),
          ],
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purple : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.purple : Colors.grey.withOpacity(0.35),
          ),
        ),
        child: Text(
          label,
          style: AppText.body(11, color: isSelected ? Colors.white : AppColors.inkSub),
        ),
      ),
    );
  }

  Widget _progressRow({
    required IconData icon,
    required String   label,
    required double   fraction,
    required Color    color,
    required bool     done,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: done ? color : AppColors.inkMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.body(12, color: done ? color : AppColors.inkSub),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    done ? color : color.withOpacity(0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (done)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(Icons.check_circle_rounded, size: 14, color: color),
          ),
      ],
    );
  }

  // ── Class / Educator section ──────────────────────────────────────────────────
  //
  // Shows ONE of three states:
  //   • Teacher  → "Go to Educator Dashboard" button
  //   • Student with a class → joined class badge + leave option
  //   • Student without a class → "Join a Class" entry card
  Widget _buildClassSection() {
    final role      = UserSession.role;
    final classCode = UserSession.classCode;

    if (role == 'teacher') {
      return _educatorEntryCard(alreadyTeacher: true);
    }
    if (classCode != null && classCode.isNotEmpty) {
      return _joinedClassCard(classCode);
    }
    return _joinClassCard();
  }

  /// Card shown to a student who has already joined a class.
  Widget _joinedClassCard(String code) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.purple.withOpacity(0.2), width: 1.2),
        boxShadow: AppShadows.soft,
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.purpleLight,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(Icons.school_rounded, color: AppColors.purple, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Enrolled in a class', style: AppText.head(13, color: AppColors.purple)),
          Text('Code: $code', style: AppText.body(12, color: AppColors.inkSub)),
        ])),
        GestureDetector(
          onTap: _leaveClass,
          child: Text('Leave', style: AppText.body(12, color: AppColors.error)),
        ),
      ]),
    );
  }

  /// Entry card for students to join a class.
  Widget _joinClassCard() {
    return GestureDetector(
      onTap: _showJoinClassSheet,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.grey.withOpacity(0.15), width: 1.2),
          boxShadow: AppShadows.soft,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.group_add_rounded, color: Color(0xFF388E3C), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Join a Class', style: AppText.head(13)),
            Text('Enter your teacher\'s code to share your progress.',
                style: AppText.body(12, color: AppColors.inkSub)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkMuted, size: 20),
        ]),
      ),
    );
  }

  /// Entry card / button to reach the educator dashboard.
  Widget _educatorEntryCard({required bool alreadyTeacher}) {
    return GestureDetector(
      onTap: () async {
        if (!alreadyTeacher) {
          // First time: confirm the role upgrade
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Switch to Teacher Mode?'),
              content: const Text(
                  'This will create a class code you can share with your students. '
                  'You can still access all student activities.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Yes, switch'),
                ),
              ],
            ),
          );
          if (confirm != true) return;
        }
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EducatorDashboard()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF4C46C8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.soft,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              alreadyTeacher ? 'Educator Dashboard' : 'Switch to Teacher Mode',
              style: AppText.head(13, color: Colors.white),
            ),
            Text(
              alreadyTeacher
                  ? 'View your class and student progress'
                  : 'Get a class code and track your students',
              style: AppText.body(12, color: Colors.white70),
            ),
          ])),
          const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 20),
        ]),
      ),
    );
  }

  // ── Join class bottom sheet ──────────────────────────────────────────────────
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Join a Class', style: AppText.head(20)),
            const SizedBox(height: 6),
            Text('Ask your teacher for their 6-letter class code.',
                style: AppText.body(14, color: AppColors.inkSub)),
            const SizedBox(height: 20),
            TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: 6,
              ),
              decoration: InputDecoration(
                counterText: '',
                hintText: 'ABC123',
                hintStyle: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                  color: Colors.grey.withOpacity(0.3),
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: () async {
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
                      const SnackBar(content: Text('Successfully joined the class! 🎉')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Code not found. Check with your teacher.'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                child: Text('Join Class', style: AppText.head(16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 8),
          ]),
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
        title: const Text('Leave class?'),
        content: const Text('Your progress will stay, but your teacher won\'t see updates.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ClassCodeService.leaveClass(uid);
    if (mounted) {
      UserSession.setClassCodeLocal(null);
      setState(() {});
    }
  }

  // ── Celebration overlay ───────────────────────────────────────────────────────
  Widget _buildCelebrationOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            // Confetti behind the banner
            Lottie.asset(
              'assets/confetti.json',
              repeat: false,
              fit: BoxFit.cover,
            ),
            // Sliding success banner
            SlideTransition(
              position: _bannerSlide,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.celebration_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          '🎉 Daily goal complete! 🌟',
                          style: AppText.head(15, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
