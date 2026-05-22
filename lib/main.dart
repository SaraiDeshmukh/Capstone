import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/core/local/progressmanager.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/pages/signinpage.dart';
import 'features/auth/pages/signup.dart';
import 'features/assessment/pages/assessmentpage.dart';
import 'features/activity/pages/activitiespage.dart';
import 'features/dashboard/pages/dashboard.dart';
import 'features/activity/activities/wordoftheday.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirebaseAuthProvider()),
        ChangeNotifierProvider(create: (_) => UserSession()),
        // UserProgressManager is a singleton ChangeNotifier — registering it
        // here means context.watch<UserProgressManager>() rebuilds correctly
        // anywhere in the tree when results are added or reset.
        ChangeNotifierProvider<UserProgressManager>.value(
          value: UserProgressManager(),
        ),
      ],
      child: const ReadFlowApp(),
    ),
  );
}

class ReadFlowApp extends StatelessWidget {
  const ReadFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReadFlow',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.pageBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple,
          background: AppColors.pageBg,
          surface: AppColors.surface,
          primary: AppColors.purple,
        ),
        useMaterial3: true,
        splashFactory: InkRipple.splashFactory,
        textTheme: TextTheme(
          headlineLarge:  AppText.head(48),
          headlineMedium: AppText.head(32),
          headlineSmall:  AppText.head(24),
          titleLarge:     AppText.head(20),
          titleMedium:    AppText.head(17),
          bodyLarge:      AppText.body(16),
          bodyMedium:     AppText.body(14),
          bodySmall:      AppText.body(12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.purple,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.purple,
            side: const BorderSide(color: AppColors.purple, width: 1.6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.purple, width: 1.8),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/':           (context) => const WelcomePage(),
        '/signin':     (context) => const SignInPage(),
        '/signup':     (context) => const SignUpPage(),
        '/assessment': (context) => const UnifiedAssessmentStepper(),
        '/activities': (context) => const ActivitiesPage(),
        '/dashboard':  (context) => const LearningDashboard(),
        '/wordoftheday': (context) => const WordOfTheDayPage(),
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WELCOME PAGE
// ─────────────────────────────────────────────────────────────────────────────

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  bool _isCheckingAuth = true;
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAuth());
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkAuth() async {
    if (!mounted) return;
    await context.read<FirebaseAuthProvider>().handleGoogleRedirectResult();
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await context.read<UserSession>().init();
      if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
      return;
    }
    if (mounted) setState(() => _isCheckingAuth = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.purple),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 32),

              // ── Hero ────────────────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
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
                  // Logo
                  Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.soft,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset('assets/thereadflowlogo.png', fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  Text('ReadFlow', style: AppText.head(34, color: AppColors.purple)),
                  const SizedBox(height: 8),
                  Text(
                    'The personalised reading companion\nfor fluency',
                    style: AppText.body(15, color: AppColors.inkSub),
                    textAlign: TextAlign.center,
                  ),
                ]),
              ),

              const SizedBox(height: 32),

              // ── Feature pills ────────────────────────────────────────────────
              Wrap(
                spacing: 10, runSpacing: 10,
                alignment: WrapAlignment.center,
                children: const [
                  AppPill('🎤 Read Aloud',   bg: AppColors.purpleLight, fg: AppColors.purple),
                  AppPill('🧠 Comprehension', bg: AppColors.tealLight,   fg: AppColors.teal),
                  AppPill('🔠 Spelling',      bg: AppColors.pinkLight,   fg: AppColors.pink),
                  AppPill('📚 Vocabulary',    bg: AppColors.goldLight,   fg: AppColors.gold),
                ],
              ),

              const SizedBox(height: 32),

              // ── CTAs ─────────────────────────────────────────────────────────
              AppPrimaryBtn(
                label: 'Sign In',
                icon: Icons.login_rounded,
                onTap: () => Navigator.pushNamed(context, '/signin'),
              ),
              const SizedBox(height: 12),
              AppOutlineBtn(
                label: 'Take Proficiency Assessment',
                icon: Icons.quiz_outlined,
                onTap: () => Navigator.pushNamed(context, '/assessment'),
              ),

              const SizedBox(height: 36),

              // ── Tagline ──────────────────────────────────────────────────────
              Text(
                '"Step by Step, Word by Word"',
                style: AppText.head(15, color: AppColors.purple, w: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'ReadFlow listens as you read aloud, offering real-time '
                'feedback and a learning path that adapts as you grow.\n'
                'Learning feels like playing with ReadFlow.',
                style: AppText.body(13, color: AppColors.inkSub),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
            ]),
          ),
        ),
      ),
    );
  }
}
