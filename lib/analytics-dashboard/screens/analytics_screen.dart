import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:se_lab_project/analytics-dashboard/models/analytics_data.dart';

class AnalyticsScreen extends StatefulWidget {
  final String? userId; // Optional: for testing with specific user

  const AnalyticsScreen({super.key, this.userId});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late Future<AnalyticsData> _future;
  List<Map<String, dynamic>> _quizAttempts = [];
  Map<String, dynamic> _userStats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? userEmail;

      if (widget.userId != null) {
        userEmail = widget.userId;
      } else {
        final user = _auth.currentUser;
        if (user == null) {
          _future = Future.value(_getEmptyAnalytics());
          setState(() => _isLoading = false);
          return;
        }
        userEmail = user.email;
      }

      if (userEmail == null) {
        _future = Future.value(_getEmptyAnalytics());
        setState(() => _isLoading = false);
        return;
      }

      print('Fetching analytics for user: $userEmail');

      final querySnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userEmail)
          .orderBy('createdAt', descending: true)
          .get();

      print('Query returned ${querySnapshot.docs.length} documents');

      if (querySnapshot.docs.isNotEmpty) {
        _quizAttempts = querySnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;

          print('Processing document ${doc.id}: $data');

          DateTime createdAtDate;
          final createdAt = data['createdAt'];

          if (createdAt is Timestamp) {
            createdAtDate = createdAt.toDate();
          } else if (createdAt is DateTime) {
            createdAtDate = createdAt;
          } else {
            try {
              if (createdAt is String) {
                createdAtDate = DateTime.parse(createdAt);
              } else {
                createdAtDate = DateTime.now();
              }
            } catch (e) {
              print('Error parsing date: $e');
              createdAtDate = DateTime.now();
            }
          }

          double percentage;
          final percentageValue = data['percentage'];
          if (percentageValue is int) {
            percentage = percentageValue.toDouble();
          } else if (percentageValue is double) {
            percentage = percentageValue;
          } else if (percentageValue is String) {
            percentage = double.tryParse(percentageValue) ?? 0.0;
          } else {
            percentage = 0.0;
          }

          return {
            'id': doc.id,
            'subject': data['subject']?.toString() ?? 'Unknown',
            'difficulty': data['difficulty']?.toString() ?? 'Medium',
            'score': (data['score'] is int ? (data['score'] as int).toDouble() : (data['score'] as double?) ?? 0.0),
            'total': (data['total'] as int?) ?? 10,
            'percentage': percentage,
            'createdAt': createdAtDate,
            'userId': data['userId']?.toString() ?? userEmail,
            'userUid': data['userUid']?.toString() ?? '',
          };
        }).toList();

        print('Successfully processed ${_quizAttempts.length} attempts');

        if (_quizAttempts.isNotEmpty) {
          print('First attempt: ${_quizAttempts.first}');
        }
      } else {
        print('No quiz results found for user: $userEmail');

        try {
          final allResults = await _firestore
              .collection('quiz_results')
              .limit(1)
              .get();

          print('quiz_results collection exists with ${allResults.size} total documents');

          if (allResults.docs.isNotEmpty) {
            print('Sample document: ${allResults.docs.first.data()}');
            print('Sample user in database: ${allResults.docs.first.data()['userId']}');
          }
        } catch (e) {
          print('Error checking collection: $e');
        }
      }

      _future = Future.value(_processAnalyticsData());
    } catch (e) {
      print('Error loading analytics: $e');
      _future = Future.value(_getEmptyAnalytics());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  AnalyticsData _processAnalyticsData() {
    print('Processing analytics data with ${_quizAttempts.length} attempts');

    if (_quizAttempts.isEmpty) {
      print('No quiz attempts to process');
      return _getEmptyAnalytics();
    }

    final totalQuizzes = _quizAttempts.length;
    print('Total quizzes: $totalQuizzes');

    final avgScore = _quizAttempts.fold(0.0, (sum, attempt) =>
    sum + (attempt['percentage'] as double)) / totalQuizzes;
    print('Average score: $avgScore');

    double improvement = 0;
    if (totalQuizzes >= 10) {
      final sortedByDate = List<Map<String, dynamic>>.from(_quizAttempts)
        ..sort((a, b) => (a['createdAt'] as DateTime).compareTo(b['createdAt'] as DateTime));

      final firstFive = sortedByDate.take(5).toList();
      final lastFive = sortedByDate.sublist(sortedByDate.length - 5);

      final firstAvg = firstFive.fold(0.0, (sum, a) => sum + (a['percentage'] as double)) / 5;
      final lastAvg = lastFive.fold(0.0, (sum, a) => sum + (a['percentage'] as double)) / 5;

      improvement = lastAvg - firstAvg;
      print('Improvement (10+ quizzes): $improvement');
    } else if (totalQuizzes >= 2) {
      final sortedByDate = List<Map<String, dynamic>>.from(_quizAttempts)
        ..sort((a, b) => (a['createdAt'] as DateTime).compareTo(b['createdAt'] as DateTime));

      final first = sortedByDate.first;
      final last = sortedByDate.last;

      improvement = (last['percentage'] as double) - (first['percentage'] as double);
      print('Improvement (2-9 quizzes): $improvement');
    }

    final lastTen = _quizAttempts.take(10).toList();
    final performanceOverTime = lastTen.map((a) =>
    (a['percentage'] as double)).toList();

    print('Performance over time: $performanceOverTime');

    while (performanceOverTime.length < 10) {
      performanceOverTime.add(0.0);
    }

    final topicPerformance = <String, double>{};
    final topicCounts = <String, List<double>>{};

    for (final attempt in _quizAttempts) {
      final topic = (attempt['subject'] as String);
      final percentage = (attempt['percentage'] as double);

      if (!topicCounts.containsKey(topic)) {
        topicCounts[topic] = <double>[];
      }
      topicCounts[topic]!.add(percentage);
    }

    for (final entry in topicCounts.entries) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      topicPerformance[entry.key] = avg;
    }

    print('Topic performance: $topicPerformance');

    final difficultyCounts = {'Easy': 0, 'Medium': 0, 'Hard': 0};
    for (final attempt in _quizAttempts) {
      final difficulty = (attempt['difficulty'] as String);
      difficultyCounts[difficulty] = difficultyCounts[difficulty]! + 1;
    }

    final totalDifficulty = difficultyCounts.values.reduce((a, b) => a + b);
    final difficultyDistribution = <String, double>{
      'Easy': totalDifficulty > 0 ? (difficultyCounts['Easy']! / totalDifficulty * 100) : 33.33,
      'Medium': totalDifficulty > 0 ? (difficultyCounts['Medium']! / totalDifficulty * 100) : 33.33,
      'Hard': totalDifficulty > 0 ? (difficultyCounts['Hard']! / totalDifficulty * 100) : 33.33,
    };

    print('Difficulty distribution: $difficultyDistribution');

    final sortedTopics = topicPerformance.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final strongTopics = sortedTopics.take(2).map((e) => e.key).toList();
    final weakTopics = sortedTopics.length > 2
        ? sortedTopics.sublist(sortedTopics.length - 2).map((e) => e.key).toList()
        : <String>[];

    print('Strong topics: $strongTopics');
    print('Weak topics: $weakTopics');

    final recentActivities = _quizAttempts.take(3).map((attempt) {
      return RecentActivity(
        topic: (attempt['subject'] as String),
        difficulty: (attempt['difficulty'] as String),
        date: DateFormat('yyyy-MM-dd').format(attempt['createdAt'] as DateTime),
        score: (attempt['score'] as double).toInt(),
        total: (attempt['total'] as int),
      );
    }).toList();

    print('Recent activities count: ${recentActivities.length}');

    final result = AnalyticsData(
      avgScore: double.parse(avgScore.toStringAsFixed(1)),
      totalQuizzes: totalQuizzes,
      improvement: double.parse(improvement.toStringAsFixed(1)),
      avgTime: 8.2, // Default value since timeTaken is not in current schema
      performanceOverTime: performanceOverTime.cast<double>(),
      topicPerformance: Map<String, double>.from(topicPerformance),
      difficultyDistribution: Map<String, double>.from(difficultyDistribution),
      strongTopics: strongTopics.cast<String>(),
      weakTopics: weakTopics.cast<String>(),
      recentActivities: List<RecentActivity>.from(recentActivities),
    );

    print('Analytics data created successfully');
    return result;
  }

  AnalyticsData _getEmptyAnalytics() {
    return AnalyticsData(
      avgScore: 0,
      totalQuizzes: 0,
      improvement: 0,
      avgTime: 0,
      performanceOverTime: <double>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      topicPerformance: <String, double>{},
      difficultyDistribution: <String, double>{
        'Easy': 33.33,
        'Medium': 33.33,
        'Hard': 33.33
      },
      strongTopics: <String>[],
      weakTopics: <String>[],
      recentActivities: <RecentActivity>[],
    );
  }

  Future<void> _refreshData() async {
    await _loadAnalyticsData();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading analytics...'),
          ],
        ),
      )
          : FutureBuilder<AnalyticsData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Show empty state if no data
          if (_quizAttempts.isEmpty) {
            return Column(
              children: [
                // Clean Gradient Header
                _buildCleanHeader(),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.analytics_outlined,
                            size: 100,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'No Analytics Data Yet',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Start taking quizzes to see your performance analytics',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'User: ${widget.userId ?? _auth.currentUser?.email ?? "Unknown"}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.quiz),
                            label: const Text('Take Your First Quiz'),
                            onPressed: () {
                              Navigator.pop(context); // Go back to home
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh Data'),
                            onPressed: _refreshData,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          if (snapshot.hasError) {
            return Column(
              children: [
                // Clean Gradient Header
                _buildCleanHeader(),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 16),
                        const Text(
                          'Failed to load analytics',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _refreshData,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final data = snapshot.data!;
          return _buildAnalyticsContent(data);
        },
      ),
    );
  }

  Widget _buildAnalyticsContent(AnalyticsData data) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Gradient Header
            _buildCleanHeader(),

            // Summary Cards
            Container(
              padding: const EdgeInsets.all(16),
              child: _summaryCards(data),
            ),

            const SizedBox(height: 8),

            // Rest of the content
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Performance Over Time'),
                  const SizedBox(height: 8),
                  sectionCard(
                    child: SizedBox(height: 240, child: _lineChart(data)),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Performance by Topic'),
                  const SizedBox(height: 8),
                  sectionCard(
                    child: SizedBox(height: 240, child: _barChart(data)),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Difficulty Distribution'),
                  const SizedBox(height: 8),
                  sectionCard(
                    child: SizedBox(height: 200, child: _pieChart(data)),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Topic Insights'),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _topicCard('Strong Areas', data.strongTopics, Colors.green),
                      const SizedBox(width: 12),
                      _topicCard('Needs Practice', data.weakTopics, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Recent Activity'),
                  const SizedBox(height: 8),
                  _recentActivity(data),
                  const SizedBox(height: 20),

                  // Data summary
                  _dataSummary(data),

                  // Refresh hint
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 8),
                        Text(
                          'Pull down to refresh data',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* ---------------- CLEAN GRADIENT HEADER ---------------- */
  Widget _buildCleanHeader() {
    return SafeArea(
      bottom: false, // ✅ protect top only
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A6CF7), Color(0xFF9B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                const Expanded(
                  child: Text(
                    'Performance Analytics',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Track your progress, identify strengths, and improve your learning journey',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _summaryCards(AnalyticsData data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _statCard('Avg Score', '${data.avgScore}%', Icons.bar_chart,
            [Colors.blue, Colors.blueAccent], data.totalQuizzes > 0),
        _statCard('Quizzes', '${data.totalQuizzes}', Icons.quiz,
            [Colors.purple, Colors.deepPurple], data.totalQuizzes > 0),
        _statCard('Improvement', '${data.improvement >= 0 ? '+' : ''}${data.improvement}%',
            Icons.trending_up, [data.improvement >= 0 ? Colors.green : Colors.red, Colors.teal],
            data.totalQuizzes >= 2),
        _statCard('Avg Time', '${data.avgTime}m', Icons.timer,
            [Colors.orange, Colors.deepOrange], data.totalQuizzes > 0),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, List<Color> colors, bool hasData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: colors),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const Spacer(),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              hasData ? value : '--',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          if (!hasData) ...[
            const SizedBox(height: 4),
            Text(
              'No data',
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  /* ---------------- COMMON ---------------- */
  Widget sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  /* ---------------- LINE CHART ---------------- */
  Widget _lineChart(AnalyticsData data) {
    if (data.totalQuizzes == 0) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timeline, size: 60, color: Colors.grey),
            SizedBox(height: 12),
            Text('No performance data yet', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        gridData: const FlGridData(show: true, horizontalInterval: 25),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 36,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}%',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                // SIMULATED CR-03: Improve analytics chart label readability
                final index = value.toInt();
              
                if (index >= 0 && index < data.performanceOverTime.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Quiz ${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  );
                }
              
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            barWidth: 3,
            color: const Color(0xFF6366F1),
            spots: List.generate(
              data.performanceOverTime.length,
                  (i) => FlSpot(i.toDouble(), data.performanceOverTime[i]),
            ),
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF6366F1).withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  /* ---------------- BAR CHART ---------------- */
  Widget _barChart(AnalyticsData data) {
    final topics = data.topicPerformance.keys.toList();
    if (topics.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 60, color: Colors.grey),
            SizedBox(height: 12),
            Text('No topic data available', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 100,
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 36,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}%',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < topics.length) {
                  return Padding(
                    // SIMULATED CR-03: Improve analytics chart label readability
                    padding: const EdgeInsets.only(top: 4.0),
                    child: SizedBox(
                      width: 65,
                      child: Text(
                        topics[index],
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        barGroups: List.generate(topics.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: data.topicPerformance[topics[i]]!,
                width: 20,
                color: _getTopicColor(topics[i]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                rodStackItems: [],
              ),
            ],
          );
        }),
      ),
    );
  }

  Color _getTopicColor(String topic) {
    final colors = [
      const Color(0xFF6366F1),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
    ];
    final index = topic.hashCode % colors.length;
    return colors[index];
  }

  /* ---------------- PIE CHART ---------------- */
  Widget _pieChart(AnalyticsData data) {
    final entries = data.difficultyDistribution.entries.toList();

    return PieChart(
      PieChartData(
        centerSpaceRadius: 40,
        sectionsSpace: 4,
        sections: entries.map((e) {
          final color = e.key == 'Easy'
              ? Colors.green
              : e.key == 'Medium'
              ? Colors.orange
              : Colors.red;
          return PieChartSectionData(
            value: e.value,
            title: '${e.key}\n${e.value.toStringAsFixed(1)}%',
            color: color,
            radius: 60,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList(),
      ),
    );
  }

  /* ---------------- TOPICS ---------------- */
  Widget _topicCard(String title, List<String> topics, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            if (topics.isEmpty)
              Text(
                'No data available',
                style: TextStyle(color: Colors.grey.withOpacity(0.7), fontSize: 12),
              )
            else
              ...topics.map((t) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: Text(
                  t,
                  style: const TextStyle(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )),
          ],
        ),
      ),
    );
  }

  /* ---------------- RECENT ACTIVITY ---------------- */
  Widget _recentActivity(AnalyticsData data) {
    if (data.recentActivities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        child: const Center(
          child: Text(
            'No recent quiz activity',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: data.recentActivities.map((a) {
        final percentage = (a.score / a.total * 100).round();
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getTopicColor(a.topic).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  a.topic[0],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getTopicColor(a.topic),
                  ),
                ),
              ),
            ),
            title: Text(
              a.topic,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Row(
              children: [
                difficultyChip(a.difficulty),
                const SizedBox(width: 8),
                Text(a.date, style: const TextStyle(fontSize: 12)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$percentage%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _getScoreColor(percentage),
                  ),
                ),
                Text(
                  '${a.score}/${a.total}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget difficultyChip(String level) {
    Color color = level == 'Easy'
        ? Colors.green
        : level == 'Medium'
        ? Colors.orange
        : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        level,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getScoreColor(int percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  Widget _dataSummary(AnalyticsData data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSummaryItem('Total Attempts', '${data.totalQuizzes}'),
              const SizedBox(width: 16),
              _buildSummaryItem('Topics Covered', '${data.topicPerformance.length}'),
              const SizedBox(width: 16),
              _buildSummaryItem('Last Updated', DateFormat('h:mm a').format(DateTime.now())),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Based on ${data.totalQuizzes} quiz ${data.totalQuizzes == 1 ? 'attempt' : 'attempts'}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
