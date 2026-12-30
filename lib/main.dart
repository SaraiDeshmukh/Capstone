import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/local/dyslexia_settings.dart';
import 'core/local/learner_stats.dart';
import 'core/local/progressmanager.dart';
import 'core/local/user_session.dart';
import 'core/services/speaker.dart';
import 'core/theme/ds.dart';
import 'features/activity/activities/wordoftheday.dart';
import 'features/activity/pages/activitiespage.dart';
import 'features/assessment/pages/assessmentpage.dart';
import 'features/auth/pages/signinpage.dart';
import 'features/auth/pages/signup.dart';
import 'features/auth/provider/auth_provider.dart';
import 'features/dashboard/pages/dashboard.dart';
import 'features/landing/pages/landing_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Flo's loading screen in web/index.html stays up while these load.
  final letters = DyslexiaSettings();
  await letters.init();
  await AppText.load();
  // Flo has to be there for the first tap (see voice_engine_web.dart).
  Speaker.instance;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirebaseAuthProvider()),
        ChangeNotifierProvider(create: (_) => UserSession(), lazy: false),
        ChangeNotifierProvider<UserProgressManager>.value(
          value: UserProgressManager(),
        ),
        ChangeNotifierProvider<LearnerStats>.value(
          value: LearnerStats.instance,
        ),
        ChangeNotifierProvider<DyslexiaSettings>.value(value: letters),
      ],
      child: const ReadFlowApp(),
    ),
  );
}

class ReadFlowApp extends StatefulWidget {
  const ReadFlowApp({super.key});

  @override
  State<ReadFlowApp> createState() => _ReadFlowAppState();
}

class _ReadFlowAppState extends State<ReadFlowApp> {
  late final _letters = context.read<DyslexiaSettings>();

  @override
  void initState() {
    super.initState();
    _letters.addListener(_redraw);
  }

  @override
  void dispose() {
    _letters.removeListener(_redraw);
    super.dispose();
  }

  /// Draws every widget again when "Easier letters" is switched, also the
  /// const ones, which Flutter would skip.
  void _redraw() {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    setState(() {});
    (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReadFlow',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.pageBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.surface,
        ),
        textTheme: TextTheme(
          bodyLarge: AppText.body(18),
          bodyMedium: AppText.body(16),
          titleLarge: AppText.head(22),
        ),
      ),
      routes: _pages,
      // Everyone starts at the gate, also after a refresh or from a link to
      // one page, so there is always a page to go back to.
      onGenerateInitialRoutes:
          (name) => [
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/'),
              builder: (_) => LandingGate(wanted: name),
            ),
          ],
      onUnknownRoute:
          (_) => MaterialPageRoute<void>(builder: (_) => const LandingGate()),
    );
  }
}

final Map<String, WidgetBuilder> _pages = {
  '/': (_) => const LandingGate(),
  '/signin': (_) => const SignInPage(),
  '/signup': (_) => const SignUpPage(),
  '/assessment': (_) => const UnifiedAssessmentStepper(),
  '/activities': (_) => const ActivitiesPage(),
  '/dashboard': (_) => const LearningDashboard(),
  '/wordoftheday': (_) => const WordOfTheDayPage(),
};

/// Sends people who are already signed in straight to their home page.
class LandingGate extends StatefulWidget {
  const LandingGate({super.key, this.wanted = '/'});

  /// The page in the address bar when the app was opened.
  final String wanted;

  @override
  State<LandingGate> createState() => _LandingGateState();
}

class _LandingGateState extends State<LandingGate> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final google =
        await context.read<FirebaseAuthProvider>().handleGoogleRedirectResult();
    if (!mounted) return;
    if (FirebaseAuth.instance.currentUser != null) {
      Navigator.pushReplacementNamed(context, '/dashboard');
      return;
    }
    setState(() => _checking = false);
    if (google.problem case final problem?) {
      showNote(context, problem);
      return;
    }
    final wanted = widget.wanted == '/dashboard' ? '/signin' : widget.wanted;
    if (wanted != '/' && _pages.containsKey(wanted)) {
      Navigator.pushNamed(context, wanted);
    }
  }

  @override
  Widget build(BuildContext context) =>
      _checking ? const LoadingPage() : const LandingPage();
}
