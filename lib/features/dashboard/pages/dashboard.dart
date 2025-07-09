import 'package:first_app/core/local/user_session.dart';
import 'package:first_app/features/assessment/pages/assessmentpage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../activity/pages/activitiespage.dart';
import '../../../progressreport.dart';

class LearningDashboard extends StatelessWidget {
  const LearningDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<UserSession>().init();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Learning Dashboard"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, ${context.watch<UserSession>().name}! 👋',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'What would you like to do today?',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 40),
            _dashboardButton(
              context,
              title: '🎮 Go to Activities',
              subtitle: 'Explore reading games and challenges',
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ActivitiesPage(),
                    ),
                  ),
            ),
            _dashboardButton(
              context,
              title: '📊 View Progress Report',
              subtitle: 'See how much you’ve improved!',
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProgressReportPage(),
                    ),
                  ),
            ),
            _dashboardButton(
              context,
              title: '📝 Retake CEFR Assessment',
              subtitle: 'Check your current reading level',
              onTap:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UnifiedAssessmentStepper(),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
