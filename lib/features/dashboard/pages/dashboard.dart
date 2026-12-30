import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/user_session.dart';
import '../../../core/theme/ds.dart';
import '../../../core/widgets/flo.dart';
import '../../activity/pages/activitiespage.dart';
import '../../badges/pages/badges_page.dart';
import '../../educator/pages/educator_dashboard.dart';
import '../../progress/pages/progress_report.dart';
import '../../settings/pages/settings_page.dart';
import '../widgets/nav_bar.dart';
import 'home_tab.dart';

/// Where everyone lands after signing in. Teachers get their class; children
/// get five pages with a bar at the bottom to move between them.
class LearningDashboard extends StatefulWidget {
  const LearningDashboard({super.key});
  @override
  State<LearningDashboard> createState() => _LearningDashboardState();
}

class _LearningDashboardState extends State<LearningDashboard> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (FirebaseAuth.instance.currentUser == null) {
      Navigator.pushReplacementNamed(context, '/signin');
      return;
    }
    await context.read<UserSession>().init();
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<UserSession>();
    if (!_ready) return const LoadingPage();
    return UserSession.isTeacher
        ? const EducatorDashboard()
        : const DashboardTabs();
  }
}

/// The five pages for children, with the bar at the bottom.
class DashboardTabs extends StatefulWidget {
  const DashboardTabs({super.key});
  @override
  State<DashboardTabs> createState() => _DashboardTabsState();
}

class _DashboardTabsState extends State<DashboardTabs> {
  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) => PopScope(
    // The browser's back button goes to Home first, then out.
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _open(0);
    },
    child: Scaffold(
      backgroundColor: AppColors.pageBg,
      bottomNavigationBar: NavBar(selected: _tab, onSelect: _open),
      body: switch (_tab) {
        0 => HomeTab(onOpenTab: _open),
        1 => const ActivitiesPage(showBack: false),
        2 => const ProgressReportPage(showBack: false),
        3 => const BadgesPage(showBack: false),
        _ => const SettingsPage(showBack: false),
      },
    ),
  );
}

/// Flo keeps a child company while something loads. Teachers, and anyone not
/// yet known to be a child, only see the turning circle.
class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  bool _child = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  /// The role that was saved on this device the last time this account was
  /// used.
  Future<void> _check() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final prefs = await SharedPreferences.getInstance();
      if (mounted && prefs.getString('role_$uid') == 'student') {
        setState(() => _child = true);
      }
    } catch (e) {
      debugPrint('LoadingPage: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBg,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_child) ...[
            const Flo(size: 150, eyes: FloEyes.reading),
            const SizedBox(height: 18),
            Text(
              'Getting your books ready…',
              style: AppText.body(20, w: FontWeight.w800),
            ),
            const SizedBox(height: 18),
          ],
          const SizedBox.square(
            dimension: 32,
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 4,
            ),
          ),
        ],
      ),
    ),
  );
}
