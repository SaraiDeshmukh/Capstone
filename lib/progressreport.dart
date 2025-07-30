import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressReportPage extends StatefulWidget {
  const ProgressReportPage({super.key});

  @override
  State<ProgressReportPage> createState() => _ProgressReportPageState();
}

class _ProgressReportPageState extends State<ProgressReportPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Add loading state
  bool _isLoading = true;
  String? _errorMessage;

  Map<String, List<int>> pronunciationData = {};
  Map<String, List<int>> comprehensionData = {};
  Map<String, List<int>> grammarData = {};
  Map<String, List<int>> spellingData = {};
  Map<String, List<int>> vocabularyData = {};
  List<int> wpmData = [];
  List<String> dateLabels = [];
List<Map<String, dynamic>> levelProgression = [];
  late Map<String, int> weeklySummary;

  Future<void> _loadLevelProgression() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  final data = userDoc.data();
  if (data == null) return;

  final lastResetTimestamp = data['lastResetTimestamp'];
  final resetReason = data['resetReason'];
  final cefrLevel = data['cefrLevel'];

  if (lastResetTimestamp != null && resetReason != null && cefrLevel != null) {
    final formattedDate = lastResetTimestamp is Timestamp
        ? lastResetTimestamp.toDate().toString().split(' ').first
        : lastResetTimestamp.toString().split(' ').first;

    setState(() {
      levelProgression = [
        {
          'date': formattedDate,
          'category': resetReason.toString().split('change to').first.trim(),
          'level': cefrLevel,
        }
      ];
    });
  }
}

  @override
  void initState() {
    super.initState();
      migrateProgressToFlatCollection();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadProgressData(); // Load Firestore data
_loadLevelProgression();
}

// Updated _loadProgressData method with better date handling and latest attempt logic
Future<void> _loadProgressData() async {
  try {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _errorMessage = 'No user logged in';
        _isLoading = false;
      });
      return;
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('progress')
        .where('uid', isEqualTo: user.uid)
        .orderBy('timestamp')
        .get();

    if (snapshot.docs.isEmpty) {
      setState(() {
        _errorMessage = 'No progress data found';
        _isLoading = false;
      });
      return;
    }

    // Group by date and activity to get latest attempt per day
    Map<String, Map<String, dynamic>> latestAttempts = {};
    Map<String, int> latestWpmByDate = {};

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = now;

    int weeklyCorrect = 0;
    int weeklyTotal = 0;
    int weeklyTime = 0;
    int weeklyActivityCount = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final activity = data['activity'] as String? ?? '';
      final category = data['category'] as String? ?? '';
      final correct = (data['correct'] ?? 0).toInt();
      final total = (data['total'] ?? 1).toInt();
    final score = total == 0 ? 0 : ((correct / total) * 100).round();
      final wpm = (data['wpm'] ?? 0).toInt();
      final timeMinutes = (data['timeMinutes'] ?? 0).toInt();

      final timestampField = data['timestamp'];
      DateTime timestamp = timestampField is Timestamp
          ? timestampField.toDate()
          : DateTime.tryParse(timestampField.toString()) ?? DateTime.now();

      final dateKey = "${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}";
      final uniqueKey = "$activity|$category|$dateKey";

      // Store latest attempt for each activity/category/date combination
      if (!latestAttempts.containsKey(uniqueKey) || 
          timestamp.isAfter((latestAttempts[uniqueKey]!['timestamp'] as DateTime))) {
        latestAttempts[uniqueKey] = {
          'activity': activity,
          'category': category,
          'score': score,
          'wpm': wpm,
          'timestamp': timestamp,
          'dateKey': dateKey,
        };
      }

      // For WPM, get the latest WPM reading per date (regardless of activity)
      if (wpm > 0) {
        if (!latestWpmByDate.containsKey(dateKey) || 
            timestamp.isAfter(DateTime.parse("$dateKey 00:00:00"))) {
          latestWpmByDate[dateKey] = wpm;
        }
      }

      // Weekly summary calculation
      if (timestamp.isAfter(startOfWeek) && timestamp.isBefore(endOfWeek.add(const Duration(days: 1)))) {
weeklyCorrect += correct is int ? correct : (correct as num).toInt();
weeklyTotal += total is int ? total : (total as num).toInt();
weeklyTime += timeMinutes is int ? timeMinutes : (timeMinutes as num).toInt(); 
        weeklyActivityCount++;
      }
    }

    // Process the data for charts
    Map<String, List<int>> tempPron = {};
    Map<String, List<int>> tempComp = {};
    Map<String, List<int>> tempGram = {};
    Map<String, List<int>> tempSpell = {};
    Map<String, List<int>> tempVocab = {};
    
    // Get unique dates and sort them
    Set<String> allDates = {};
    latestAttempts.values.forEach((attempt) {
      allDates.add(attempt['dateKey']);
    });
    latestWpmByDate.keys.forEach((date) {
      allDates.add(date);
    });
    
    List<String> sortedDates = allDates.toList()..sort();
    
    // Create display labels (MM-DD format)
    List<String> tempDates = sortedDates.map((dateKey) {
      final parts = dateKey.split('-');
      return "${parts[1]}-${parts[2]}"; // MM-DD format
    }).toList();

    // Organize data by category and activity
    latestAttempts.values.forEach((attempt) {
      final activity = attempt['activity'];
      final category = attempt['category'];
      final score = attempt['score'];

      switch (category.toLowerCase()) {
        case 'pronunciation':
          tempPron.putIfAbsent(activity, () => []).add(score);
          break;
        case 'comprehension':
          tempComp.putIfAbsent(activity, () => []).add(score);
          break;
        case 'grammar':
          tempGram.putIfAbsent(activity, () => []).add(score);
          break;
        case 'spelling':
          tempSpell.putIfAbsent(activity, () => []).add(score);
          break;
        case 'vocabulary':
          tempVocab.putIfAbsent(activity, () => []).add(score);
          break;
      }
    });

    // Create WPM data array matching the sorted dates
    List<int> tempWpmData = [];
    for (String dateKey in sortedDates) {
      if (latestWpmByDate.containsKey(dateKey)) {
        tempWpmData.add(latestWpmByDate[dateKey]!);
      }
    }

    setState(() {
      pronunciationData = tempPron;
      comprehensionData = tempComp;
      grammarData = tempGram;
      spellingData = tempSpell;
      vocabularyData = tempVocab;
      wpmData = tempWpmData;
      dateLabels = tempDates;

      weeklySummary = {
        "totalActivities": weeklyActivityCount,
        "correctAnswers": weeklyCorrect,
        "incorrectAnswers": weeklyTotal - weeklyCorrect,
        "totalTimeMinutes": weeklyTime,
      };

      _isLoading = false;
    });
  } catch (e) {
    setState(() {
      _errorMessage = 'Error loading data: $e';
      _isLoading = false;
    });
  }
}

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  Future<void> migrateProgressToFlatCollection() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    print('Not logged in');
    return;
  }

  final userProgressRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('progress');

  final flatProgressRef = FirebaseFirestore.instance.collection('progress');

  final snapshot = await userProgressRef.get();
  print('Found ${snapshot.docs.length} docs to migrate.');

  for (var doc in snapshot.docs) {
    final data = doc.data();

    // Add uid to data if not already there
    data['uid'] = user.uid;

    await flatProgressRef.add(data); // create new doc in flat structure
    print('Migrated: ${data['activity']}');
  }

  print('✅ Migration complete!');
}


  Widget buildMultiActivityChart(
  String title,
  Map<String, List<int>> activitiesData,
  List<String> labels,
  Color primaryColor,
  IconData icon,
  bool isPercentage,
) {
  // Show message if no data
  if (activitiesData.isEmpty) {
    return _buildNoDataCard(title, icon, primaryColor);
  }

  List<Color> activityColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.brown,
  ];

  return FadeTransition(
    opacity: _fadeAnimation,
    child: Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Legend
            Wrap(
              spacing: 16,
              children: activitiesData.entries.map((entry) {
                int index = activitiesData.keys.toList().indexOf(entry.key);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: activityColors[index % activityColors.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (labels.length - 1).toDouble(),
                  minY: isPercentage ? 0 : null,
                  maxY: isPercentage ? 100 : null,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: labels.length > 10 ? 2.0 : 1.0, // Show every 2nd label if too many
                        getTitlesWidget: (value, _) {
                          int index = value.toInt();
                          if (index >= 0 && index < labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: isPercentage ? 20 : null, // Equal gaps for percentage
                        getTitlesWidget: (value, _) {
                          return Text(
                            isPercentage ? '${value.toInt()}%' : value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: activitiesData.entries.map((entry) {
                    int index = activitiesData.keys.toList().indexOf(entry.key);
                    Color lineColor = activityColors[index % activityColors.length];
                    
                    return LineChartBarData(
                      spots: entry.value.asMap().entries.map((dataEntry) {
                        return FlSpot(dataEntry.key.toDouble(), dataEntry.value.toDouble());
                      }).toList(),
                      isCurved: true,
                      barWidth: 2.5,
                      color: lineColor,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: lineColor, // Use the same color as the line
                          );
                        },
                      ),
                      belowBarData: BarAreaData(show: false),
                    );
                  }).toList(),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    drawVerticalLine: false,
                    horizontalInterval: isPercentage ? 20 : 20, // Equal gaps
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

 Widget buildEnhancedLineChart(
  String title,
  List<int> data,
  List<String> labels,
  Color primaryColor,
  IconData icon,
) {
  // Show message if no data
  if (data.isEmpty) {
    return _buildNoDataCard(title, icon, primaryColor);
  }

  // Calculate appropriate Y-axis range for WPM data
  int minValue = data.reduce((a, b) => a < b ? a : b);
  int maxValue = data.reduce((a, b) => a > b ? a : b);
  
  // Add some padding to the range
  int padding = ((maxValue - minValue) * 0.1).ceil().clamp(5, 50);
  double chartMinY = (minValue - padding).clamp(0, double.infinity).toDouble();
  double chartMaxY = (maxValue + padding).toDouble();
  
  // Calculate appropriate interval for Y-axis labels
  double range = chartMaxY - chartMinY;
  double interval = (range / 5).ceilToDouble(); // Show about 5-6 labels

  return FadeTransition(
    opacity: _fadeAnimation,
    child: Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTrendColor(data),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getTrendIcon(data),
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getTrendText(data),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (labels.length - 1).toDouble(),
                  minY: chartMinY,
                  maxY: chartMaxY,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: labels.length > 10 ? 2.0 : 1.0, // Show every 2nd label if too many
                        getTitlesWidget: (value, _) {
                          int index = value.toInt();
                          if (index >= 0 && index < labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: interval,
                        getTitlesWidget: (value, _) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.asMap().entries.map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.toDouble());
                      }).toList(),
                      isCurved: true,
                      barWidth: 3,
                      color: primaryColor,
                      gradient: LinearGradient(
                        colors: [
                          primaryColor.withOpacity(0.8),
                          primaryColor,
                        ],
                      ),
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: primaryColor,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            primaryColor.withOpacity(0.2),
                            primaryColor.withOpacity(0.05),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildNoDataCard(String title, IconData icon, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Icon(
              Icons.bar_chart,
              color: Colors.grey[300],
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'No data available',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Color _getTrendColor(List<int> data) {
    if (data.length < 2) return Colors.grey;
    int first = data.first;
    int last = data.last;
    if (last > first) return Colors.green;
    if (last < first) return Colors.red;
    return Colors.orange;
  }

  IconData _getTrendIcon(List<int> data) {
    if (data.length < 2) return Icons.trending_flat;
    int first = data.first;
    int last = data.last;
    if (last > first) return Icons.trending_up;
    if (last < first) return Icons.trending_down;
    return Icons.trending_flat;
  }

  String _getTrendText(List<int> data) {
    if (data.length < 2) return "Stable";
    int first = data.first;
    int last = data.last;
    double change = ((last - first) / first * 100);
    if (change > 0) return "+${change.toStringAsFixed(1)}%";
    if (change < 0) return "${change.toStringAsFixed(1)}%";
    return "0%";
  }
  Map<String, String> _generateCategoryFeedback() {
  Map<String, String> feedback = {};

  Map<String, Map<String, List<int>>> allData = {
    "Pronunciation": pronunciationData,
    "Comprehension": comprehensionData,
    "Grammar": grammarData,
    "Spelling": spellingData,
    "Vocabulary": vocabularyData,
  };

  allData.forEach((category, activities) {
    final allScores = activities.values.expand((e) => e).toList();

    if (allScores.isEmpty) {
      feedback[category] = "Try some $category activities this week!";
    } else {
      int latest = allScores.last;
      if (latest == 100) {
        feedback[category] = "Outstanding $category performance! 🌟";
      } else if (latest >= 80) {
        feedback[category] = "Great job in $category!";
      } else if (latest < 50) {
        feedback[category] = "Practice more $category activities!";
      }
    }
  });

  return feedback;
}

  Widget buildLevelProgressionCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.trending_up, color: Colors.purple, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'Level Progression',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const Text(
  "You level up your CEFR level when: you score at least 80% accuracy in every activity of each category!",
  style: TextStyle(fontSize: 14, color: Colors.grey),
),
const SizedBox(height: 12),

            const SizedBox(height: 16),
            ...levelProgression.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: _getLevelColor(item['level'] as String),
                    width: 4,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['category'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['date'] as String,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getLevelColor(item['level'] as String),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item['level'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'A1':
        return Colors.green;
      case 'A2':
        return Colors.blue;
      case 'B1':
        return Colors.orange;
      case 'B2':
        return Colors.red;
      case 'C1':
        return Colors.purple;
      case 'C2':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  Widget buildWeeklySummaryCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.analytics, color: Colors.blue, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'Weekly Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    "Activities",
                    weeklySummary['totalActivities'].toString(),
                    Icons.assignment,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryItem(
                    "Correct",
                    weeklySummary['correctAnswers'].toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    "Incorrect",
                    weeklySummary['incorrectAnswers'].toString(),
                    Icons.cancel,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryItem(
                    "Time",
                    "${weeklySummary['totalTimeMinutes']} min",
                    Icons.schedule,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }


 Widget buildFeedbackCard() {
  final suggestions = _generateCategoryFeedback();

  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 2,
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.feedback, color: Colors.green, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Feedback',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: suggestions.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    '• ${entry.value}',
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Progress Report',
          style: GoogleFonts.leagueSpartan(
            fontWeight: FontWeight.bold,
            color: const Color.fromARGB(255, 0, 0, 0),
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        elevation: 0,
        foregroundColor: const Color.fromARGB(255, 8, 8, 8),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProgressData, // Add refresh button
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProgressData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildMultiActivityChart('Reading Fluency (%)', pronunciationData, dateLabels, Colors.blue, Icons.record_voice_over, true),
                      buildEnhancedLineChart('Reading Speed (WPM)', wpmData, dateLabels, Colors.green, Icons.speed),
                      buildMultiActivityChart('Comprehension Score (%)', comprehensionData, dateLabels, Colors.orange, Icons.psychology, true),
                      buildMultiActivityChart('Grammar Score (%)', grammarData, dateLabels, Colors.purple, Icons.spellcheck, true),
                      buildMultiActivityChart('Spelling Score (%)', spellingData, dateLabels, Colors.red, Icons.abc, true),
                      buildMultiActivityChart('Vocabulary Score (%)', vocabularyData, dateLabels, Colors.teal, Icons.menu_book, true),
                      buildLevelProgressionCard(),
                      buildWeeklySummaryCard(),
                      buildFeedbackCard(),
                    ],
                  ),
                ),
    );
  }
    }