import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/assessment/pages/assessmentpage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../shared/widgets/rf_dashboard_button.dart';
import '../../activity/pages/activitiespage.dart';
import '../../progress/pages/progress_report.dart';

class LearningDashboard extends StatefulWidget {
  const LearningDashboard({super.key});
  @override
  State<LearningDashboard> createState() => _LearningDashboardState();
}

class _LearningDashboardState extends State<LearningDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }
      context.read<UserSession>().init();
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();
    final name    = session.name.isNotEmpty ? session.name : 'Learner';
    final level   = UserSession.cefrLevel;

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
      body: FadeTransition(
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
    );
  }
}
