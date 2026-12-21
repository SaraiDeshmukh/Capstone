import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/core/local/progressmanager.dart';
import 'package:first_app/core/local/dyslexia_settings.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/core/utils/links.dart';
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
        ChangeNotifierProvider<UserProgressManager>.value(
          value: UserProgressManager(),
        ),
        ChangeNotifierProvider(create: (_) {
          final s = DyslexiaSettings();
          s.init();
          return s;
        }),
      ],
      child: const ReadFlowApp(),
    ),
  );
}

class ReadFlowApp extends StatelessWidget {
  const ReadFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<DyslexiaSettings>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReadFlow',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.pageBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          background: AppColors.pageBg,
          surface: AppColors.surface,
          primary: AppColors.primary,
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
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/':             (context) => const WelcomePage(),
        '/signin':       (context) => const SignInPage(),
        '/signup':       (context) => const SignUpPage(),
        '/assessment':   (context) => const UnifiedAssessmentStepper(),
        '/activities':   (context) => const ActivitiesPage(),
        '/dashboard':    (context) => const LearningDashboard(),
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
    with TickerProviderStateMixin {
  bool _isCheckingAuth = true;

  // Page entrance fade
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  // Mascot scale-in
  late AnimationController _logoCtrl;
  late Animation<double>   _logoScale;
  late Animation<double>   _logoFade;

  // Berry badge pulse
  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  // Background blobs — eight slowly drifting shapes
  late AnimationController _blob1Ctrl;
  late AnimationController _blob2Ctrl;
  late AnimationController _blob3Ctrl;
  late AnimationController _blob4Ctrl;
  late AnimationController _blob5Ctrl;
  late AnimationController _blob6Ctrl;
  late AnimationController _blob7Ctrl;

  // Flo mascot float bob
  late AnimationController _floFloat;

  @override
  void initState() {
    super.initState();

    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoFade = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut);

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _blob1Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 8))
      ..repeat(reverse: true);
    _blob2Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 11))
      ..repeat(reverse: true);
    _blob3Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 14))
      ..repeat(reverse: true);
    _blob4Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 9))
      ..repeat(reverse: true);
    _blob5Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 13))
      ..repeat(reverse: true);
    _blob6Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 7))
      ..repeat(reverse: true);
    _blob7Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 16))
      ..repeat(reverse: true);
    _floFloat = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAuth());
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _logoCtrl.dispose();
    _pulseCtrl.dispose();
    _blob1Ctrl.dispose();
    _blob2Ctrl.dispose();
    _blob3Ctrl.dispose();
    _blob4Ctrl.dispose();
    _blob5Ctrl.dispose();
    _blob6Ctrl.dispose();
    _blob7Ctrl.dispose();
    _floFloat.dispose();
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
    if (mounted) {
      setState(() => _isCheckingAuth = false);
      _logoCtrl.forward();
    }
  }

  // ── Animated background blobs ─────────────────────────────────────────────

  Widget _buildAnimatedBlobs() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _blob1Ctrl, _blob2Ctrl, _blob3Ctrl, _blob4Ctrl, _blob5Ctrl,
        _blob6Ctrl, _blob7Ctrl,
      ]),
      builder: (_, __) {
        final t1 = CurvedAnimation(parent: _blob1Ctrl, curve: Curves.easeInOut).value;
        final t2 = CurvedAnimation(parent: _blob2Ctrl, curve: Curves.easeInOut).value;
        final t3 = CurvedAnimation(parent: _blob3Ctrl, curve: Curves.easeInOut).value;
        final t4 = CurvedAnimation(parent: _blob4Ctrl, curve: Curves.easeInOut).value;
        final t5 = CurvedAnimation(parent: _blob5Ctrl, curve: Curves.easeInOut).value;
        final t6 = CurvedAnimation(parent: _blob6Ctrl, curve: Curves.easeInOut).value;
        final t7 = CurvedAnimation(parent: _blob7Ctrl, curve: Curves.easeInOut).value;
        return SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── TOP CLUSTER ─────────────────────────────────────────────
              // Large sun blob — top-right hero
              Positioned(
                top: -60 + t1 * 60,
                right: -80 + t2 * 50,
                child: _blob(220, AppColors.sun.withOpacity(0.28)),
              ),
              // Medium berry blob — top-left
              Positioned(
                top: -30 + t2 * 50,
                left: -50 + t1 * 30,
                child: _blob(150, AppColors.berry.withOpacity(0.12)),
              ),
              // Small sky blob — top-center floating high
              Positioned(
                top: 10 + t4 * 40,
                left: 80 + t3 * 60,
                child: _blob(90, AppColors.sky.withOpacity(0.20)),
              ),
              // Small leaf blob — top-right of center
              Positioned(
                top: 60 + t5 * 50,
                right: 30 + t4 * 40,
                child: _blob(80, AppColors.leaf.withOpacity(0.22)),
              ),
              // Tiny sun accent — near nav bar
              Positioned(
                top: 20 + t3 * 30,
                left: 180 + t2 * 40,
                child: _blob(55, AppColors.sun.withOpacity(0.30)),
              ),
              // Tiny berry accent — top-center-right
              Positioned(
                top: 80 + t6 * 35,
                right: 100 + t1 * 45,
                child: _blob(45, AppColors.berry.withOpacity(0.18)),
              ),
              // ── UPPER-MID CLUSTER ────────────────────────────────────────
              // Wide ellipse — left, straddling hero and mid
              Positioned(
                top: 180 + t3 * 70,
                left: -70 + t2 * 35,
                child: _blobEllipse(180, 110, AppColors.leaf.withOpacity(0.11)),
              ),
              // Sky oval — right, just below hero headline
              Positioned(
                top: 200 + t5 * 60,
                right: -55 + t6 * 40,
                child: _blobEllipse(130, 90, AppColors.sky.withOpacity(0.17)),
              ),
              // Small sun dot — between hero and mid
              Positioned(
                top: 270 + t7 * 50,
                left: 120 + t4 * 55,
                child: _blob(60, AppColors.sun.withOpacity(0.22)),
              ),
              // ── MID CLUSTER ─────────────────────────────────────────────
              // Large leaf blob — mid-left
              Positioned(
                top: 380 + t2 * 110,
                left: -80 + t3 * 40,
                child: _blob(200, AppColors.leaf.withOpacity(0.13)),
              ),
              // Sky blob — mid-right
              Positioned(
                top: 420 + t1 * 80,
                right: -60 + t4 * 55,
                child: _blob(170, AppColors.sky.withOpacity(0.16)),
              ),
              // Tiny primary dot — center mid
              Positioned(
                top: 460 + t6 * 60,
                left: 60 + t7 * 80,
                child: _blob(50, AppColors.primary.withOpacity(0.12)),
              ),
              // Tiny berry — mid floating
              Positioned(
                top: 500 + t5 * 55,
                right: 50 + t3 * 60,
                child: _blob(40, AppColors.berry.withOpacity(0.14)),
              ),
              // ── LOWER CLUSTER ───────────────────────────────────────────
              // Terracotta blob — lower-right
              Positioned(
                top: 650 + t3 * 90,
                right: -50 + t5 * 55,
                child: _blob(160, AppColors.primary.withOpacity(0.11)),
              ),
              // Berry blob — lower-left
              Positioned(
                top: 780 + t4 * 80,
                left: -45 + t1 * 50,
                child: _blob(140, AppColors.berry.withOpacity(0.09)),
              ),
              // Sun accent — lower filler right
              Positioned(
                top: 860 + t2 * 60,
                right: 20 + t3 * 40,
                child: _blob(100, AppColors.sun.withOpacity(0.15)),
              ),
              // Wide sky ellipse — very bottom
              Positioned(
                top: 960 + t7 * 70,
                left: -40 + t6 * 50,
                child: _blobEllipse(190, 110, AppColors.sky.withOpacity(0.10)),
              ),
              // Small leaf accent — bottom right
              Positioned(
                top: 1020 + t5 * 50,
                right: -30 + t4 * 40,
                child: _blob(80, AppColors.leaf.withOpacity(0.13)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _blobEllipse(double w, double h, Color color) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(w),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Scaffold(
        backgroundColor: AppColors.pageBg,
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: DotGridBackground(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Stack(
              children: [
                // ── Page content (determines Stack height) ────────────────
                Column(children: [
                  _buildTopNav(context),
                  _buildHero(context),

                  // ── Mascot strip ─────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: _buildMascotStrip(),
                  ),

                  // ── Footer ───────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 48, 20, 36),
                    child: Text(
                      'Made with care for every kind of reader · © ReadFlow',
                      style: AppText.body(10,
                          color: AppColors.inkMuted, w: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ]),

                // ── Animated blobs — above content, scroll with page ──────
                // IgnorePointer so touches pass through to the content below
                Positioned.fill(
                  child: IgnorePointer(child: _buildAnimatedBlobs()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Top navigation bar ────────────────────────────────────────────────────

  Widget _buildTopNav(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          // ReadFlow logo box
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.sun,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.ink, width: 2),
              boxShadow: AppShadows.pop,
            ),
            child: const Icon(Icons.menu_book_rounded,
                size: 20, color: AppColors.ink),
          ),
          const SizedBox(width: 10),
          Text('ReadFlow',
              style: AppText.head(20, color: AppColors.ink)),
          const Spacer(),
          // Dyslexia-friendly chip
          AppChip('Dyslexia-friendly',
              bg: AppColors.surface,
              color: AppColors.inkSub),
          const SizedBox(width: 10),
          // Sign in button
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/signin'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: AppColors.ink, width: 2),
                boxShadow: AppShadows.pop,
              ),
              child: Text('Sign in',
                  style: AppText.body(13,
                      color: AppColors.ink, w: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }

  // ── Hero section ──────────────────────────────────────────────────────────

  Widget _buildHero(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 36),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // "LEARNING, REIMAGINED" pulsing badge
        AnimatedBuilder(
          animation: _pulseAnim,
          builder: (_, child) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.berry.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                      color: AppColors.berry.withOpacity(0.30), width: 1.5),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  // Pulsing dot
                  Stack(alignment: Alignment.center, children: [
                    Container(
                      width: 14, height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.berry
                            .withOpacity(_pulseAnim.value * 0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 7, height: 7,
                      decoration: const BoxDecoration(
                          color: AppColors.berry, shape: BoxShape.circle),
                    ),
                  ]),
                  const SizedBox(width: 8),
                  Text('LEARNING, REIMAGINED',
                      style: AppText.head(11,
                          color: AppColors.berry, w: FontWeight.w700)),
                ]),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Big Fraunces headline
        FadeTransition(
          opacity: _logoFade,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Step by step,',
                style: AppText.head(40,
                    color: AppColors.ink, w: FontWeight.w800)),
            // "word by word." italic + sun underline
            Stack(
              children: [
                Text('word by word.',
                    style: AppText.head(40,
                        color: AppColors.primary,
                        w: FontWeight.w800,
                        italic: true)),
                Positioned(
                  bottom: 3,
                  left: 0,
                  right: 0,
                  child: LayoutBuilder(builder: (_, c) {
                    return Container(
                      height: 6,
                      width: c.maxWidth,
                      decoration: BoxDecoration(
                        color: AppColors.sun.withOpacity(0.70),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ]),
        ),

        const SizedBox(height: 20),

        Text(
          'ReadFlow listens as you read aloud, gives gentle real-time '
          'feedback, and turns practice into a playful quest. '
          'Built for kids who learn differently.',
          style: AppText.body(14,
              color: AppColors.inkSub, height: 1.6),
        ),

        const SizedBox(height: 16),

        // ── Research-backed / CEFR badge ─────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.sky.withOpacity(0.14),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
                color: AppColors.sky.withOpacity(0.55), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_outlined,
                  size: 16, color: AppColors.inkSub),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Research-backed · Aligned with the CEFR\n'
                  '(Common European Framework of Reference for Languages)',
                  style: AppText.body(12,
                      color: AppColors.inkSub, height: 1.5),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // Primary CTA
        AppPrimaryBtn(
          label: "Get started — it's free",
          icon: Icons.arrow_forward_rounded,
          color: AppColors.primary,
          onTap: () => Navigator.pushNamed(context, '/signin'),
        ),
        const SizedBox(height: 12),

        // Ghost CTA — now routes to /signin (sign-in gate before playing)
        AppOutlineBtn(
          label: 'Try a reading game',
          icon: Icons.sports_esports_rounded,
          onTap: () => Navigator.pushNamed(context, '/signin'),
        ),
        const SizedBox(height: 12),

        // Opens the project page in a new tab
        AppOutlineBtn(
          label: 'How it works',
          icon: Icons.lightbulb_outline_rounded,
          onTap: () => openLink(howItWorksUrl),
        ),
      ]),
    );
  }

  // ── Mascot strip — animated floating Flo (no card border) ───────────────

  Widget _buildMascotStrip() {
    return FadeTransition(
      opacity: _logoFade,
      child: AnimatedBuilder(
        animation: _floFloat,
        builder: (_, child) {
          final t = CurvedAnimation(
              parent: _floFloat, curve: Curves.easeInOut).value;
          return Column(children: [
            // Floating logo with orbit sparkles
            Transform.translate(
              offset: Offset(0, -8 + t * 16),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Glow ring behind logo
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.sun.withOpacity(0.20 + t * 0.10),
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Main logo circle
                  ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.creamSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ink, width: 2.5),
                        boxShadow: AppShadows.popLg,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                          'assets/thereadflowlogo.png', fit: BoxFit.cover),
                    ),
                  ),
                  // Orbiting sparkle ✨ — top-right
                  Positioned(
                    top: -4 + t * 8,
                    right: -10 + t * 5,
                    child: Text('✨',
                        style: TextStyle(
                            fontSize: 14 + t * 4)),
                  ),
                  // Orbiting star ⭐ — bottom-left
                  Positioned(
                    bottom: -4 + t * 6,
                    left: -8 + t * 4,
                    child: Text('⭐',
                        style: TextStyle(
                            fontSize: 11 + t * 3)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // "Hi, I'm Flo!" text — no card
            Text("Hi, I'm Flo! 👋",
                style: AppText.head(20,
                    color: AppColors.ink, w: FontWeight.w800),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text('Your reading buddy — here whenever you are.',
                style: AppText.body(13,
                    color: AppColors.inkSub, height: 1.4),
                textAlign: TextAlign.center),

          ]);
        },
      ),
    );
  }
}
