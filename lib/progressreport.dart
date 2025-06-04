import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressReportPage extends StatelessWidget {
  final List<double> pronunciationData;
  final List<double> wpmData;
  final List<double> grammarScores;
  final List<String> weeks;

  const ProgressReportPage({
    super.key,
    required this.pronunciationData,
    required this.wpmData,
    required this.grammarScores,
    required this.weeks,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Report"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text("📈 Pronunciation Accuracy", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 150, child: LineChartWidget(valuesKey: 'Pronunciation', values: [])),
            const SizedBox(height: 20),

            const Text("🚀 WPM (Words Per Minute)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 150, child: LineChartWidget(valuesKey: 'WPM', values: [])),
            const SizedBox(height: 20),

            const Text("🧠 Grammar Scores", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 150, child: LineChartWidget(valuesKey: 'Grammar', values: [])),
          ],
        ),
      ),
    );
  }
}

class LineChartWidget extends StatelessWidget {
  final String valuesKey;
  final List<double> values;

  const LineChartWidget({
    super.key,
    required this.valuesKey,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = List.generate(
      values.length,
      (index) => FlSpot(index.toDouble(), values[index]),
    );

    return LineChart(
      LineChartData(
        titlesData: FlTitlesData(show: true),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.teal,
            barWidth: 3,
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }
}
