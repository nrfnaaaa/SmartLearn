import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/quiz_analytics_service.dart';
import '../models/analytics_data.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _service = QuizAnalyticsService();
  late Future<AnalyticsData> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<AnalyticsData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load analytics'));
          }

          final data = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 20),
                _summaryCards(data),
                const SizedBox(height: 24),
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
              ],
            ),
          );
        },
      ),
    );
  }

  /* ---------------- HEADER ---------------- */
  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF4A6CF7), Color(0xFF9B5CF6)],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Analytics',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Track your progress and identify areas for improvement',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /* ---------------- SUMMARY CARDS ---------------- */
  Widget _summaryCards(AnalyticsData data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _statCard('Avg Score', '${data.avgScore}%', Icons.bar_chart, [Colors.blue, Colors.blueAccent]),
        _statCard('Quizzes', '${data.totalQuizzes}', Icons.quiz, [Colors.purple, Colors.deepPurple]),
        _statCard('Improvement', '+${data.improvement}%', Icons.trending_up, [Colors.green, Colors.teal]),
        _statCard('Avg Time', '${data.avgTime}m', Icons.timer, [Colors.orange, Colors.deepOrange]),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, List<Color> colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: colors),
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
              value,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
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
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  /* ---------------- LINE CHART ---------------- */
  Widget _lineChart(AnalyticsData data) {
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        gridData: const FlGridData(show: true, horizontalInterval: 25),
        borderData: FlBorderData(show: true),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 25, reservedSize: 36)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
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
          ),
        ],
      ),
    );
  }

  /* ---------------- BAR CHART ---------------- */
  Widget _barChart(AnalyticsData data) {
    final topics = data.topicPerformance.keys.toList();
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 100,
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(topics[value.toInt()], style: const TextStyle(fontSize: 10)),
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
                color: const Color(0xFF6366F1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }),
      ),
    );
  }

  /* ---------------- PIE CHART ---------------- */
  Widget _pieChart(AnalyticsData data) {
    return PieChart(
      PieChartData(
        centerSpaceRadius: 0,
        sectionsSpace: 2,
        sections: data.difficultyDistribution.entries.map((e) {
          final color = e.key == 'Easy' ? Colors.orange : e.key == 'Medium' ? Colors.green : Colors.red;
          return PieChartSectionData(
            value: e.value,
            title: '${e.key}\n${e.value.toInt()}%',
            color: color,
            radius: 80,
            titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...topics.map((t) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: Text(t, style: const TextStyle(fontSize: 12)),
            )),
          ],
        ),
      ),
    );
  }

  /* ---------------- RECENT ACTIVITY ---------------- */

  Widget _recentActivity(AnalyticsData data) {
    return Column(
      children: data.recentActivities.map((a) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
          ),
          child: ListTile(
            title: Text(a.topic),
            subtitle: Row(
              children: [
                difficultyChip(a.difficulty),
                const SizedBox(width: 8),
                Text(a.date),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${a.score}/${a.total}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${(a.score / a.total * 100).round()}%'),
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
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}