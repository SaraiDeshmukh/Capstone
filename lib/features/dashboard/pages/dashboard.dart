import 'package:flutter/material.dart';
import '../../../activitiespage.dart';
import '../../../progressreport.dart';
import '../../assessment/pages/assessmentpage.dart';

class LearningDashboard extends StatelessWidget {
  final String studentName;

  const LearningDashboard({super.key, required this.studentName});

  @override
  Widget build(BuildContext context) {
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
              'Hi, $studentName! 👋',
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
                      builder:
                          (context) => ProgressReportPage(
                            pronunciationData: [80, 85, 90],
                            wpmData: [30, 40, 45],
                            grammarScores: [70, 75, 80],
                            weeks: ['Week 1', 'Week 2', 'Week 3'],
                          ),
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
                      builder: (context) => const UnifiedAssessmentStepper(),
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
