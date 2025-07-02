import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressReportPage extends StatelessWidget {
  final mockPronunciationData = [
    {"timestamp": "2025-06-25", "accuracy": 82.5},
    {"timestamp": "2025-06-26", "accuracy": 85.0},
    {"timestamp": "2025-06-27", "accuracy": 88.2},
    {"timestamp": "2025-06-28", "accuracy": 91.0},
    {"timestamp": "2025-06-29", "accuracy": 87.3},
  ];

  final mockWpmData = [100, 105, 110, 108, 115];

  final mockComprehensionScores = [70, 75, 78, 82, 85];
  final mockGrammarScores = [60, 65, 68, 72, 75];
  final mockSpellingScores = [80, 82, 84, 86, 88];
  final mockVocabularyScores = [70, 74, 77, 80, 83];

  final mockDates = ["06-25", "06-26", "06-27", "06-28", "06-29"];

  final levelProgression = [
    {"date": "2025-06-01", "category": "Spelling", "level": "A2"},
    {"date": "2025-06-10", "category": "Grammar", "level": "B1"},
    {"date": "2025-06-25", "category": "Pronunciation", "level": "B2"}
  ];

  final weeklySummary = {
    "totalActivities": 23,
    "correctAnswers": 75,
    "incorrectAnswers": 15,
    "totalTimeMinutes": 89
  };

  ProgressReportPage({super.key});

  Widget buildLineChart(String title, List<int> data, List<String> labels, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      int index = value.toInt();
                      if (index >= 0 && index < labels.length) {
                        return Text(labels[index]);
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: data.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.toDouble());
                  }).toList(),
                  isCurved: true,
                  barWidth: 3,
                  color: color,
                  dotData: FlDotData(show: true),
                ),
              ],
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: false),
            ),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildLineChart('Pronunciation Accuracy (%)', mockPronunciationData.map((e) => (e['accuracy'] as num).toInt()).toList(), mockDates, Colors.blue),
            buildLineChart('Reading Speed (WPM)', mockWpmData, mockDates, Colors.green),
            buildLineChart('Comprehension Score (%)', mockComprehensionScores, mockDates, Colors.orange),
            buildLineChart('Grammar Score (%)', mockGrammarScores, mockDates, Colors.purple),
            buildLineChart('Spelling Score (%)', mockSpellingScores, mockDates, Colors.red),
            buildLineChart('Vocabulary Score (%)', mockVocabularyScores, mockDates, Colors.teal),

            Text('Level Progression', style: Theme.of(context).textTheme.titleLarge),
            ...levelProgression.map((item) => Text(
                '${item['date']} - ${item['category']}: ${item['level']}',
                style: const TextStyle(fontSize: 16))),
            const SizedBox(height: 32),

            Text('Weekly Summary', style: Theme.of(context).textTheme.titleLarge),
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Activities: ${weeklySummary['totalActivities']}"),
                    Text("Correct Answers: ${weeklySummary['correctAnswers']}"),
                    Text("Incorrect Answers: ${weeklySummary['incorrectAnswers']}"),
                    Text("Total Time Spent: ${weeklySummary['totalTimeMinutes']} mins"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
            Text('Achievements', style: Theme.of(context).textTheme.titleLarge),
            Wrap(
              spacing: 12,
              children: const [
                Chip(label: Text('🎖️ B1 Level Up')),
                Chip(label: Text('🔥 10-day Streak')),
                Chip(label: Text('🏆 Completed All Spelling Activities')),
              ],
            ),
            const SizedBox(height: 32),
            Text('Feedback', style: Theme.of(context).textTheme.titleLarge),
            Card(
              color: Colors.grey[100],
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Summary: Great improvement in pronunciation and grammar.'),
                    SizedBox(height: 8),
                    Text('Suggestions:'),
                    Text('• Focus more on comprehension activities.'),
                    Text('• Try advanced vocabulary challenges next week.'),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
