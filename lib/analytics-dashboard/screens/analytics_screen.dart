import 'package:flutter/material.dart';
import '../services/quiz_analytics_service.dart';
import '../models/analytics_data.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _service = QuizAnalyticsService();
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchAttempts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Analytics Dashboard"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final attempts = snapshot.data ?? [];
          final analytics = calculateAnalytics(attempts);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Performance Summary", 
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _summaryCards(analytics),
                
                const SizedBox(height: 32),
                const Text("Score Progress", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(height: 200, child: _performanceOverTime(attempts)),
                
                const SizedBox(height: 32),
                const Text("Performance by Topic", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(height: 200, child: _performanceByTopic(attempts)),
                
                const SizedBox(height: 32),
                const Text("Difficulty Distribution", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(height: 200, child: _difficultyPie(attempts)),
                
                const SizedBox(height: 32),
                const Text("Recent Quizzes", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                _recentActivity(attempts),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget _summaryCards(AnalyticsData data) {
  return GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 1.5,
    children: [
      _infoCard("Avg Score", "${data.avgScore.toStringAsFixed(0)}%", Colors.blue),
      _infoCard("Quizzes", "${data.totalQuizzes}", Colors.purple),
      _infoCard("Weak Topics", "${data.weakTopics.length}", Colors.redAccent),
      _infoCard("Avg Time", "${data.avgTime} min", Colors.orange),
    ],
  );
}

Widget _infoCard(String title, String value, Color color) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

Widget _performanceOverTime(List attempts) {
  if (attempts.isEmpty) return const Center(child: Text("No data"));
  return LineChart(
    LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: List.generate(attempts.length, (i) {
            final a = attempts[i];
            double score = (a['score'] ?? 0).toDouble();
            double total = (a['total'] ?? 1).toDouble();
            return FlSpot(i.toDouble(), (score / total) * 100);
          }),
          isCurved: true,
          dotData: const FlDotData(show: true),
          color: Colors.indigo,
          barWidth: 3,
        ),
      ],
    ),
  );
}

Widget _performanceByTopic(List attempts) {
  if (attempts.isEmpty) return const Center(child: Text("No data"));
  final Map<String, List<double>> topicScores = {};

  for (var a in attempts) {
    double score = (a['score'] ?? 0).toDouble();
    double total = (a['total'] ?? 1).toDouble();
    final percent = (score / total) * 100;
    topicScores.putIfAbsent(a['topic'] ?? 'Unknown', () => []).add(percent);
  }

  return BarChart(
    BarChartData(
      borderData: FlBorderData(show: false),
      titlesData: const FlTitlesData(show: false),
      barGroups: topicScores.entries.map((e) {
        final avg = e.value.reduce((a, b) => a + b) / e.value.length;
        return BarChartGroupData(
          x: topicScores.keys.toList().indexOf(e.key),
          barRods: [
            BarChartRodData(
              toY: avg,
              color: Colors.deepPurple,
              width: 16,
              borderRadius: BorderRadius.circular(4),
            )
          ],
        );
      }).toList(),
    ),
  );
}

Widget _difficultyPie(List attempts) {
  if (attempts.isEmpty) return const Center(child: Text("No data"));
  final counts = {"Easy": 0, "Medium": 0, "Hard": 0};

  for (var a in attempts) {
    String diff = a['nextDifficulty'] ?? "Medium";
    counts[diff] = (counts[diff] ?? 0) + 1;
  }

  return PieChart(
    PieChartData(
      sections: counts.entries.where((e) => e.value > 0).map((e) {
        final color = e.key == "Easy" ? Colors.green : (e.key == "Medium" ? Colors.orange : Colors.red);
        return PieChartSectionData(
          value: e.value.toDouble(),
          title: "${e.key}\n${e.value}",
          color: color,
          radius: 50,
          titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        );
      }).toList(),
    ),
  );
}

Widget _recentActivity(List attempts) {
  if (attempts.isEmpty) return const Padding(
    padding: EdgeInsets.symmetric(vertical: 20),
    child: Text("No recent activity found."),
  );
  
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: attempts.length > 5 ? 5 : attempts.length,
    itemBuilder: (context, index) {
      final a = attempts[attempts.length - 1 - index];
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: const Icon(Icons.quiz, color: Colors.indigo),
          title: Text(a['topic'] ?? "General Quiz"),
          subtitle: Text("Level: ${a['nextDifficulty'] ?? 'N/A'}"),
          trailing: Text("${a['score']}/${a['total']}", 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      );
    },
  );
}
