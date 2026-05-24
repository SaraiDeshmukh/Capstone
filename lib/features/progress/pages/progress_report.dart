// Canonical home for ProgressReportPage.
// lib/progressreport.dart is now a thin backward-compat re-export of this file.
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progressmanager.dart';
import '../../activity/pages/activitiespage.dart';

class ProgressReportPage extends StatefulWidget {
  /// When set, this page shows another user's report (educator view).
  final String? targetUid;

  /// Display name shown in the app-bar title when [targetUid] is set.
  final String? targetName;

  const ProgressReportPage({
    super.key,
    this.targetUid,
    this.targetName,
  });

  @override
  State<ProgressReportPage> createState() => _ProgressReportPageState();
}

class _ProgressReportPageState extends State<ProgressReportPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  bool _isLoading = true;
  String? _errorMessage;

  // ── Educator-view helpers ─────────────────────────────────────────────────
  /// The UID whose data we are loading (own UID when targetUid is null).
  String get _effectiveUid =>
      widget.targetUid ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  /// True when this page is showing a student's report for an educator.
  bool get _isEducatorView => widget.targetUid != null;

  /// CEFR level fetched from Firestore when showing a student's report.
  String _studentCefrLevel = 'A1';

  /// Category accuracy (0–100) computed from fetched Firestore data.
  /// Used in the category overview card when [_isEducatorView] is true.
  Map<String, double> _computedCategoryAccuracy = {};

  Map<String, List<int>> pronunciationData = {};
  Map<String, List<int>> comprehensionData = {};
  Map<String, List<int>> grammarData = {};
  Map<String, List<int>> spellingData = {};
  Map<String, List<int>> vocabularyData = {};
  List<int> wpmData = [];
  List<String> dateLabels = [];
  List<Map<String, dynamic>> levelProgression = [];

  // Safe default — no `late` keyword, so it never throws LateInitializationError.
  Map<String, int> weeklySummary = {
    'totalActivities': 0,
    'correctAnswers': 0,
    'incorrectAnswers': 0,
    'daysActive': 0,
  };

  Future<void> _loadLevelProgression() async {
    final uid = _effectiveUid;
    if (uid.isEmpty) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final data = userDoc.data();
    if (data == null) return;

    // Cache the student's CEFR level when viewing as educator.
    if (_isEducatorView && mounted) {
      setState(() {
        _studentCefrLevel = data['cefrLevel'] as String? ?? 'A1';
      });
    }

    final lastResetTimestamp = data['lastResetTimestamp'];
    final resetReason = data['resetReason'];
    final cefrLevel = data['cefrLevel'];

    if (lastResetTimestamp != null &&
        resetReason != null &&
        cefrLevel != null) {
      final formattedDate = lastResetTimestamp is Timestamp
          ? lastResetTimestamp.toDate().toString().split(' ').first
          : lastResetTimestamp.toString().split(' ').first;

      if (mounted) {
        setState(() {
          levelProgression = [
            {
              'date': formattedDate,
              'category':
                  resetReason.toString().split('change to').first.trim(),
              'level': cefrLevel,
            }
          ];
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Load persisted results only for the current user's own profile.
    // In educator view the pm is unused — accuracy is computed from Firestore.
    if (!_isEducatorView) {
      UserProgressManager().loadResultsFromPrefs();
    }

    _loadProgressData();
    _loadLevelProgression();
  }

  Future<void> _loadProgressData() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });
      }

      final uid = _effectiveUid;
      if (uid.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No user logged in';
            _isLoading = false;
          });
        }
        return;
      }

      // Fetch the 200 most-recent progress records only (pagination).
      // descending=true + limit avoids reading the entire subcollection.
      // We reverse afterward so the algorithm processes oldest→newest.
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('progress')
          .orderBy('timestamp', descending: true)
          .limit(200)
          .get();

      if (snapshot.docs.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No progress data found';
            _isLoading = false;
          });
        }
        return;
      }

      // Reverse to oldest-first so chart ordering is chronological.
      final docs = snapshot.docs.reversed.toList();

      // Group by date and activity to get latest attempt per day.
      Map<String, Map<String, dynamic>> latestAttempts = {};
      Map<String, int> latestWpmByDate = {};

      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final weekStart =
          DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

      int weeklyCorrect = 0;
      int weeklyTotal = 0;
      int weeklyActivityCount = 0;
      // Track unique dates the learner was active this week.
      Set<String> activeDaysThisWeek = {};

      for (var doc in docs) {
        final data = doc.data();
        final activity = data['activity'] as String? ?? '';
        final category = data['category'] as String? ?? '';
        final int correct = ((data['correct'] ?? 0) as num).toInt();
        final int total = ((data['total'] ?? 1) as num).toInt();
        final int score = total == 0 ? 0 : ((correct / total) * 100).round();
        final int wpm = ((data['wpm'] ?? 0) as num).toInt();

        final timestampField = data['timestamp'];
        DateTime timestamp = timestampField is Timestamp
            ? timestampField.toDate()
            : DateTime.tryParse(timestampField.toString()) ?? DateTime.now();

        final dateKey =
            "${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}";
        final uniqueKey = "$activity|$category|$dateKey";

        // Keep the latest attempt for each activity/category/date.
        if (!latestAttempts.containsKey(uniqueKey) ||
            timestamp
                .isAfter(latestAttempts[uniqueKey]!['timestamp'] as DateTime)) {
          latestAttempts[uniqueKey] = {
            'activity': activity,
            'category': category,
            'score': score,
            'wpm': wpm,
            'timestamp': timestamp,
            'dateKey': dateKey,
          };
        }

        // Latest WPM per date.
        if (wpm > 0) {
          if (!latestWpmByDate.containsKey(dateKey)) {
            latestWpmByDate[dateKey] = wpm;
          } else if (timestamp.isAfter(DateTime.parse("$dateKey 00:00:00"))) {
            latestWpmByDate[dateKey] = wpm;
          }
        }

        // Weekly stats — count every doc within the current week.
        final dayOnly =
            DateTime(timestamp.year, timestamp.month, timestamp.day);
        if (!dayOnly.isBefore(weekStart) &&
            !dayOnly.isAfter(DateTime(now.year, now.month, now.day))) {
          weeklyCorrect += correct;
          weeklyTotal += total;
          weeklyActivityCount++;
          activeDaysThisWeek.add(dateKey);
        }
      }

      // Sort dates.
      Set<String> allDates = {};
      for (var attempt in latestAttempts.values) {
        allDates.add(attempt['dateKey'] as String);
      }
      allDates.addAll(latestWpmByDate.keys);
      List<String> sortedDates = allDates.toList()..sort();

      List<String> tempDates = sortedDates.map((dateKey) {
        final parts = dateKey.split('-');
        return "${parts[1]}-${parts[2]}";
      }).toList();

      // Bucket scores by category.
      Map<String, List<int>> tempPron = {};
      Map<String, List<int>> tempComp = {};
      Map<String, List<int>> tempGram = {};
      Map<String, List<int>> tempSpell = {};
      Map<String, List<int>> tempVocab = {};

      for (var attempt in latestAttempts.values) {
        final activity = attempt['activity'] as String;
        final category = (attempt['category'] as String).toLowerCase().trim();
        final score = attempt['score'] as int;

        switch (category) {
          case 'reading fluency':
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
      }

      // WPM array aligned with sorted dates.
      List<int> tempWpmData = sortedDates
          .where((d) => latestWpmByDate.containsKey(d))
          .map((d) => latestWpmByDate[d]!)
          .toList();

      if (mounted) {
        setState(() {
          pronunciationData = tempPron;
          comprehensionData = tempComp;
          grammarData = tempGram;
          spellingData = tempSpell;
          vocabularyData = tempVocab;
          wpmData = tempWpmData;
          dateLabels = tempDates;

          weeklySummary = {
            'totalActivities': weeklyActivityCount,
            'correctAnswers': weeklyCorrect,
            'incorrectAnswers': weeklyTotal - weeklyCorrect,
            'daysActive': activeDaysThisWeek.length,
          };

          // Pre-compute category accuracy from raw chart data.
          // Used by the category overview card in educator view.
          _computedCategoryAccuracy = {
            'Reading Fluency': _avgCategoryScore(tempPron),
            'Comprehension':   _avgCategoryScore(tempComp),
            'Grammar':         _avgCategoryScore(tempGram),
            'Spelling':        _avgCategoryScore(tempSpell),
            'Vocabulary':      _avgCategoryScore(tempVocab),
          };

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error loading data: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// Average of every score value in [data] (0–100). Returns 0 when empty.
  double _avgCategoryScore(Map<String, List<int>> data) {
    final all = data.values.expand((e) => e).toList();
    if (all.isEmpty) return 0;
    return all.reduce((a, b) => a + b) / all.length;
  }

  /// Returns the next CEFR level after [current], or [current] at the top.
  String _getNextCefrLevel(String current) {
    const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    final idx = levels.indexOf(current);
    return idx >= 0 && idx < levels.length - 1 ? levels[idx + 1] : current;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ─── CEFR Hero Card ────────────────────────────────────────────────────────

  Widget _buildCefrHeroCard(UserProgressManager pm) {
    final currentLevel =
        _isEducatorView ? _studentCefrLevel : UserSession.cefrLevel;
    final nextLevel = _isEducatorView
        ? _getNextCefrLevel(currentLevel)
        : UserSession.getNextCefrLevel();
    final atTop = currentLevel == nextLevel;

    // Overall progress = average category completion fraction (0–1).
    double totalProgress = 0;
    if (_isEducatorView) {
      // Derived from Firestore chart data when viewing a student.
      for (final acc in _computedCategoryAccuracy.values) {
        totalProgress += (acc / 80).clamp(0.0, 1.0);
      }
      if (_computedCategoryAccuracy.isEmpty) totalProgress = 0;
    } else {
      for (final cat in SkillCategory.values) {
        if (pm.isCategoryLeveledUp(cat)) {
          totalProgress += 1.0;
        } else {
          final accFraction =
              (pm.getCategoryAccuracy(cat) / 80).clamp(0.0, 1.0);
          totalProgress += accFraction;
        }
      }
    }
    final divisor = _isEducatorView
        ? (_computedCategoryAccuracy.isEmpty
            ? 1
            : _computedCategoryAccuracy.length)
        : SkillCategory.values.length;
    final overallFraction =
        (totalProgress / divisor).clamp(0.0, 1.0);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.purple, AppColors.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.glow(AppColors.purple),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('CEFR Level',
                        style: AppText.body(13, color: Colors.white)),
                  ),
                  const Spacer(),
                  if (!atTop)
                    Text('Next: $nextLevel',
                        style: AppText.body(13,
                            color: Colors.white.withOpacity(0.85))),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(currentLevel,
                      style: AppText.head(64,
                          color: Colors.white, w: FontWeight.w800)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          atTop
                              ? 'You\'ve reached the top!'
                              : 'Keep practising to reach $nextLevel',
                          style: AppText.body(13,
                              color: Colors.white.withOpacity(0.9)),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: atTop ? 1.0 : overallFraction,
                            backgroundColor:
                                Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white),
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          atTop
                              ? 'Master level achieved 🎉'
                              : '${(overallFraction * 100).round()}% toward $nextLevel',
                          style: AppText.body(11,
                              color: Colors.white.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Category Overview Card ────────────────────────────────────────────────

  Widget _buildCategoryOverviewCard(UserProgressManager pm) {
    final categories = [
      _CategoryInfo('Reading Fluency', SkillCategory.ReadingFluency,
          const Color(0xFF8ACBCC), Icons.record_voice_over),
      _CategoryInfo('Comprehension', SkillCategory.Comprehension,
          const Color(0xFFC77DFF), Icons.psychology),
      _CategoryInfo(
          'Grammar', SkillCategory.Grammar, Colors.orange, Icons.spellcheck),
      _CategoryInfo('Spelling', SkillCategory.Spelling, Colors.red, Icons.abc),
      _CategoryInfo(
          'Vocabulary', SkillCategory.Vocabulary, Colors.teal, Icons.menu_book),
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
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
                      color: AppColors.purpleLight,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.bar_chart_rounded,
                        color: AppColors.purple, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text('Skill Overview', style: AppText.head(18)),
                  const Spacer(),
                  Text('Need ≥80% accuracy',
                      style: AppText.body(11, color: AppColors.inkMuted)),
                ],
              ),
              const SizedBox(height: 20),
              ...categories.map((cat) {
                final double accuracy = _isEducatorView
                    ? (_computedCategoryAccuracy[cat.name] ?? 0)
                    : pm.getCategoryAccuracy(cat.skill);
                final int attempts =
                    _isEducatorView ? 0 : pm.getCategoryAttempts(cat.skill);
                final bool leveled = _isEducatorView
                    ? accuracy >= 80
                    : pm.isCategoryLeveledUp(cat.skill);
                return _buildCategoryBar(cat, accuracy, attempts, leveled);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBar(
      _CategoryInfo cat, double accuracy, int attempts, bool leveled) {
    final fraction = (accuracy / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(cat.icon, size: 16, color: cat.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(cat.name,
                    style: AppText.body(13,
                        color: AppColors.ink, w: FontWeight.w500)),
              ),
              if (leveled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text('✓ Mastered',
                      style: AppText.body(11,
                          color: AppColors.success, w: FontWeight.w600)),
                )
              else
                Text('${accuracy.round()}% accuracy',
                    style: AppText.body(11, color: AppColors.inkMuted)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              backgroundColor: Colors.grey.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                  leveled ? Colors.green : cat.color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Chart builders ────────────────────────────────────────────────────────

  Widget buildMultiActivityChart(
    String title,
    Map<String, List<int>> activitiesData,
    List<String> labels,
    Color primaryColor,
    IconData icon,
    bool isPercentage,
  ) {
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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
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
                  Expanded(child: Text(title, style: AppText.head(17))),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                children: activitiesData.entries.map((entry) {
                  int index =
                      activitiesData.keys.toList().indexOf(entry.key);
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: activityColors[
                              index % activityColors.length],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(entry.key,
                          style: AppText.body(12,
                              color: AppColors.inkSub,
                              w: FontWeight.w500)),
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
                          interval: labels.length > 10 ? 2.0 : 1.0,
                          getTitlesWidget: (value, _) {
                            int index = value.toInt();
                            if (index >= 0 && index < labels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(labels[index],
                                    style: AppText.body(11,
                                        color: AppColors.inkSub)));
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: isPercentage ? 20 : null,
                          getTitlesWidget: (value, _) {
                            return Text(
                              isPercentage
                                  ? '${value.toInt()}%'
                                  : value.toInt().toString(),
                              style:
                                  AppText.body(11, color: AppColors.inkSub),
                            );
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    lineBarsData: activitiesData.entries.map((entry) {
                      int index =
                          activitiesData.keys.toList().indexOf(entry.key);
                      Color lineColor =
                          activityColors[index % activityColors.length];
                      return LineChartBarData(
                        spots: entry.value
                            .asMap()
                            .entries
                            .map((dataEntry) => FlSpot(
                                dataEntry.key.toDouble(),
                                dataEntry.value.toDouble()))
                            .toList(),
                        isCurved: true,
                        barWidth: 2.5,
                        color: lineColor,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) =>
                              FlDotCirclePainter(
                            radius: 3,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: lineColor,
                          ),
                        ),
                        belowBarData: BarAreaData(show: false),
                      );
                    }).toList(),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      show: true,
                      drawHorizontalLine: true,
                      drawVerticalLine: false,
                      horizontalInterval: 20,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      ),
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
    if (data.isEmpty) {
      return _buildNoDataCard(title, icon, primaryColor);
    }

    int minValue = data.reduce((a, b) => a < b ? a : b);
    int maxValue = data.reduce((a, b) => a > b ? a : b);
    int padding = ((maxValue - minValue) * 0.1).ceil().clamp(5, 50);
    double chartMinY =
        (minValue - padding).clamp(0, double.infinity).toDouble();
    double chartMaxY = (maxValue + padding).toDouble();
    double range = chartMaxY - chartMinY;
    double interval = (range / 5).ceilToDouble();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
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
                  Expanded(child: Text(title, style: AppText.head(17))),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTrendColor(data),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getTrendIcon(data),
                            size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          _getTrendText(data),
                          style: AppText.body(12,
                              color: Colors.white,
                              w: FontWeight.w500),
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
                          interval: labels.length > 10 ? 2.0 : 1.0,
                          getTitlesWidget: (value, _) {
                            int index = value.toInt();
                            if (index >= 0 && index < labels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(labels[index],
                                    style: AppText.body(11,
                                        color: AppColors.inkSub)));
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
                              style:
                                  AppText.body(11, color: AppColors.inkSub),
                            );
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: data
                            .asMap()
                            .entries
                            .map((entry) => FlSpot(
                                entry.key.toDouble(),
                                entry.value.toDouble()))
                            .toList(),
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
                          getDotPainter: (spot, percent, barData, index) =>
                              FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: primaryColor,
                          ),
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
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.2),
                        strokeWidth: 1,
                      ),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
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
                Expanded(child: Text(title, style: AppText.head(17))),
              ],
            ),
            const SizedBox(height: 40),
            Icon(Icons.bar_chart_rounded, color: AppColors.border, size: 60),
            const SizedBox(height: 16),
            Text(
              'No data yet — complete some activities!',
              style: AppText.body(14, color: AppColors.inkMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Color _getTrendColor(List<int> data) {
    if (data.length < 2) return Colors.grey;
    return data.last > data.first
        ? Colors.green
        : data.last < data.first
            ? Colors.red
            : Colors.orange;
  }

  IconData _getTrendIcon(List<int> data) {
    if (data.length < 2) return Icons.trending_flat;
    return data.last > data.first
        ? Icons.trending_up
        : data.last < data.first
            ? Icons.trending_down
            : Icons.trending_flat;
  }

  String _getTrendText(List<int> data) {
    if (data.length < 2) return "Stable";
    double change = ((data.last - data.first) / data.first * 100);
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
          feedback[category] = "Great job in $category! Keep it up.";
        } else if (latest < 50) {
          feedback[category] =
              "Practice more $category activities — you'll get there!";
        }
      }
    });

    return feedback;
  }

  Widget buildLevelProgressionCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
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
                    color: AppColors.purpleLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.trending_up_rounded,
                      color: AppColors.purple, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Level Progression', style: AppText.head(17)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isEducatorView
                  ? "Student advances when scoring ≥80% accuracy across all 5 skill categories."
                  : "You level up when you score ≥80% accuracy across all 5 skill categories.",
              style: AppText.body(13, color: AppColors.inkSub),
            ),
            const SizedBox(height: 16),
            if (levelProgression.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('No level changes recorded yet.',
                    style: AppText.body(14, color: AppColors.inkMuted)),
              )
            else
              ...levelProgression.map((item) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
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
                              Text(item['category'] as String,
                                  style: AppText.body(14,
                                      w: FontWeight.w600,
                                      color: AppColors.ink)),
                              const SizedBox(height: 4),
                              Text(item['date'] as String,
                                  style: AppText.body(12,
                                      color: AppColors.inkSub)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getLevelColor(item['level'] as String),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(item['level'] as String,
                              style:
                                  AppText.head(12, color: Colors.white)),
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

  // ─── Weekly Summary Card ───────────────────────────────────────────────────

  Widget buildWeeklySummaryCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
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
                    color: AppColors.purpleLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.calendar_today_rounded,
                      color: AppColors.purple, size: 20),
                ),
                const SizedBox(width: 12),
                Text('This Week', style: AppText.head(18)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    "Activities",
                    weeklySummary['totalActivities'].toString(),
                    Icons.assignment_turned_in,
                    const Color(0xFF8ACBCC),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryItem(
                    "Correct",
                    weeklySummary['correctAnswers'].toString(),
                    Icons.check_circle_outline,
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
                    Icons.cancel_outlined,
                    Colors.redAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryItem(
                    "Days Active",
                    "${weeklySummary['daysActive']} / 7",
                    Icons.local_fire_department,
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

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(value, style: AppText.head(20, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: AppText.body(12, color: AppColors.inkSub),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // ─── Feedback Card ─────────────────────────────────────────────────────────

  Widget buildFeedbackCard() {
    final suggestions = _generateCategoryFeedback();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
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
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.lightbulb_rounded,
                      color: AppColors.success, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Personalised Feedback', style: AppText.head(17)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                    color: AppColors.success.withOpacity(0.25), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: suggestions.entries
                    .map((entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text('• ${entry.value}',
                              style: AppText.body(14, color: AppColors.ink)),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Subscribe to UserProgressManager via Provider so the Skill Overview card
    // rebuilds automatically when results are added or reset — no manual setState.
    final pm = context.watch<UserProgressManager>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  size: 16, color: AppColors.ink),
            ),
          ),
        ),
        title: Column(children: [
          Text(
            widget.targetName != null
                ? '${widget.targetName}\'s Report'
                : 'Progress Report',
            style: AppText.head(18),
          ),
          Text(
            'Level ${_isEducatorView ? _studentCefrLevel : UserSession.cefrLevel}',
            style: AppText.body(12, color: AppColors.inkSub),
          ),
        ]),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded, color: AppColors.purple),
              onPressed: () {
                _loadProgressData();
                _loadLevelProgression();
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.purple),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: AppColors.purpleLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.bar_chart_rounded,
                              color: AppColors.purple, size: 48),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _errorMessage == 'No progress data found'
                              ? 'No activities yet!'
                              : 'Couldn\'t load your data',
                          style: AppText.head(20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage == 'No progress data found'
                              ? 'Complete some activities and come back to track your progress.'
                              : _errorMessage!,
                          style:
                              AppText.body(14, color: AppColors.inkSub),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        if (_errorMessage == 'No progress data found' &&
                            !_isEducatorView) ...[
                          ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ActivitiesPage()),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Start an Activity'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.purple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _loadProgressData,
                            child: Text('Refresh',
                                style: AppText.body(13,
                                    color: AppColors.inkMuted)),
                          ),
                        ] else
                          ElevatedButton.icon(
                            onPressed: _loadProgressData,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.purple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ① CEFR hero — reads pm from Provider, always up-to-date.
                      _buildCefrHeroCard(pm),
                      // ② Skill category progress bars from Provider pm.
                      _buildCategoryOverviewCard(pm),
                      // ③ Weekly snapshot.
                      buildWeeklySummaryCard(),
                      // ④ Detailed charts.
                      buildMultiActivityChart(
                          'Reading Fluency (%)',
                          pronunciationData,
                          dateLabels,
                          const Color(0xFF8ACBCC),
                          Icons.record_voice_over,
                          true),
                      buildEnhancedLineChart('Reading Speed (WPM)', wpmData,
                          dateLabels, Colors.green, Icons.speed),
                      buildMultiActivityChart(
                          'Comprehension Score (%)',
                          comprehensionData,
                          dateLabels,
                          Colors.orange,
                          Icons.psychology,
                          true),
                      buildMultiActivityChart(
                          'Grammar Score (%)',
                          grammarData,
                          dateLabels,
                          const Color(0xFFC77DFF),
                          Icons.spellcheck,
                          true),
                      buildMultiActivityChart('Spelling Score (%)',
                          spellingData, dateLabels, Colors.red, Icons.abc,
                          true),
                      buildMultiActivityChart(
                          'Vocabulary Score (%)',
                          vocabularyData,
                          dateLabels,
                          Colors.teal,
                          Icons.menu_book,
                          true),
                      // ⑤ History & feedback.
                      buildLevelProgressionCard(),
                      buildFeedbackCard(),
                    ],
                  ),
                ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _CategoryInfo {
  final String name;
  final SkillCategory skill;
  final Color color;
  final IconData icon;

  const _CategoryInfo(this.name, this.skill, this.color, this.icon);
}
