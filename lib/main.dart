import 'package:firebase_core/firebase_core.dart';
import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/pages/signinpage.dart';
import 'features/auth/pages/signup.dart';
import 'features/assessment/pages/assessmentpage.dart';
import 'package:google_fonts/google_fonts.dart';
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
        textTheme: TextTheme(
          // League Spartan for headings
          headlineLarge: GoogleFonts.leagueSpartan(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
          headlineMedium: GoogleFonts.leagueSpartan(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          // lexend for body text
          bodyLarge: GoogleFonts.lexend(fontSize: 18, color: Colors.black),
          bodyMedium: GoogleFonts.lexend(fontSize: 14, color: Colors.black),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/signin': (context) => const SignInPage(),
        '/signup': (context) => const SignUpPage(),
        '/assessment': (context) => const UnifiedAssessmentStepper(),
        '/activities': (context) => const ActivitiesPage(),
        '/dashboard': (context) => const LearningDashboard(),
        '/wordoftheday': (context) => const WordOfTheDayPage(),
      },
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF8ACBCC),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // "Welcome to" text
              Text(
                'Welcome to',
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: 16),
              
              // Logo/Image
              Image.asset(
                'assets/thereadflowlogo.png', 
                height: 100, // Adjust size as needed
                width: 100,  // Adjust size as needed
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              
              // "ReadFlow" text
              Text(
                'ReadFlow',
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: 20),
              
              Text(
                'The Personalized Reading Companion for Fluency.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/signin');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text('Get Started: Sign In', style: textTheme.bodyLarge),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/assessment');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  'Start English Proficiency Assessment',
                  style: textTheme.bodyLarge,
                ),
              ),

              const SizedBox(height: 60),
              Text(
                "Step by Step, Word by Word",
                style: textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "ReadFlow listens as you read aloud, offering real-time feedback and a learning path that adapts as you grow.\n"
                "Whether you're just beginning to read, or need a little extra support; learning feels like playing with ReadFlow.\n"
                "This is learning, reimagined.",
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}