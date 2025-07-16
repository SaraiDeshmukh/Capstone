import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/features/assessment/pages/assessmentpage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../activity/pages/activitiespage.dart';
import '../../../progressreport.dart';
import 'package:google_fonts/google_fonts.dart';

class LearningDashboard extends StatelessWidget {
  const LearningDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<UserSession>().init();
    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          "Learning Dashboard", style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: MediaQuery.of(context).size.height - kToolbarHeight,
    ),
    child: IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Welcome Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
  'Hi ${context.watch<UserSession>().name}! 👋',
  style: GoogleFonts.leagueSpartan(
    fontWeight: FontWeight.bold,
    fontSize: 32, // Added font size here
    color: Color(0xFFC77DFF),
  ),
),
                    const SizedBox(height: 12),
                    const Text(
                      'What would you like to do today?',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              // Dashboard Buttons
              _dashboardButton(
                context,
                title: '🎮 Go to Activities',
                subtitle: 'Explore reading games and challenges',
                gradient: const LinearGradient(
                  colors: [Color.fromARGB(255, 235, 226, 109), Color.fromARGB(255, 221, 138, 170)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ActivitiesPage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              _dashboardButton(
                context,
                title: '📊 View Progress Report',
                subtitle: 'See how much you have improved!',
                gradient: const LinearGradient(
                  colors: [Color.fromARGB(255, 233, 136, 107), Color.fromARGB(255, 231, 118, 216)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProgressReportPage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              _dashboardButton(
                context,
                title: '📝 Retake CEFR Assessment',
                subtitle: 'Check your current reading level',
                gradient: const LinearGradient(
                  colors: [Color.fromARGB(255, 179, 224, 127), Color.fromARGB(255, 238, 137, 137)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UnifiedAssessmentStepper(),
                  ),
                ),
              ),
              const SizedBox(height: 32),
                    ],
      ),
    ),
  ),
),
    )
    );
  }

  Widget _dashboardButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Gradient gradient,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
  title,
  style: GoogleFonts.leagueSpartan(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Color.fromARGB(255, 0, 0, 0),
  ),
),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}