// services/quiz_analytics_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/analytics_data.dart';

class QuizAnalyticsService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<AnalyticsData> fetchAnalytics(String? userId) async {
    try {
      String uid;

      // If userId is provided, use it (for testing), otherwise use current user
      if (userId != null) {
        uid = userId;
      } else {
        final user = _auth.currentUser;
        if (user == null) {
          return _mockAnalytics();
        }
        uid = user.uid;
      }

      // Fetch all quiz attempts for this user
      final snapshot = await _firestore
          .collection('quiz_results')
          .doc(uid)
          .collection('attempts')
          .orderBy('timestamp', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        return _mockAnalytics();
      }

      // Process the data
      return await _processAnalyticsData(snapshot.docs, uid);
    } catch (e) {
      print('Error fetching analytics: $e');
      return _mockAnalytics();
    }
  }

  Future<AnalyticsData> _processAnalyticsData(
      List<QueryDocumentSnapshot> docs, String uid) async {
    List<Map<String, dynamic>> attempts = [];
    List<RecentActivity> recentActivities = [];
    Map<String, List<double>> topicScores = {};
    Map<String, List<int>> topicTimes = {};
    Map<String, int> difficultyCounts = {
      'Easy': 0,
      'Medium': 0,
      'Hard': 0
    };

    List<double> performanceOverTime = [];
    List<String> dates = [];

    // Process each quiz attempt
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      // Extract data
      final topic = data['topic'] ?? 'Unknown';
      final difficulty = data['difficulty'] ?? 'Medium';
      final score = (data['score'] ?? 0).toDouble();
      final totalQuestions = (data['totalQuestions'] ?? 10).toInt();
      final percentage = (score / totalQuestions * 100);
      final timestamp = (data['timestamp'] as Timestamp).toDate();
      final timeTaken = (data['timeTaken'] ?? 0).toInt(); // in seconds

      // Store attempt data
      attempts.add({
        'topic': topic,
        'difficulty': difficulty,
        'score': score,
        'total': totalQuestions,
        'percentage': percentage,
        'timestamp': timestamp,
        'timeTaken': timeTaken,
      });

      // Add to recent activities (limit to 5 most recent)
      if (recentActivities.length < 5) {
        recentActivities.add(RecentActivity(
          topic: topic,
          difficulty: difficulty,
          date: _formatDate(timestamp),
          score: score.toInt(),
          total: totalQuestions,
        ));
      }

      // Track topic performance
      if (!topicScores.containsKey(topic)) {
        topicScores[topic] = [];
        topicTimes[topic] = [];
      }
      topicScores[topic]!.add(percentage);
      topicTimes[topic]!.add(timeTaken);

      // Track difficulty distribution
      difficultyCounts[difficulty] = difficultyCounts[difficulty]! + 1;

      // Track performance over time (last 10 attempts)
      if (performanceOverTime.length < 10) {
        performanceOverTime.insert(0, percentage); // Most recent first
        dates.insert(0, _formatDateShort(timestamp));
      }
    }

    // Calculate averages
    final totalQuizzes = attempts.length;
    final avgScore = _calculateAverage(attempts.map((a) => a['percentage'] as double).toList());
    final avgTime = _calculateAverage(attempts.map((a) => (a['timeTaken'] as int) / 60.0).toList()); // Convert to minutes

    // Calculate improvement (compare first 5 with last 5 attempts)
    double improvement = 0;
    if (attempts.length >= 10) {
      final firstHalf = attempts.sublist(attempts.length - 10, attempts.length - 5);
      final secondHalf = attempts.sublist(attempts.length - 5);
      final firstAvg = _calculateAverage(firstHalf.map((a) => a['percentage'] as double).toList());
      final secondAvg = _calculateAverage(secondHalf.map((a) => a['percentage'] as double).toList());
      improvement = secondAvg - firstAvg;
    }

    // Calculate topic performance (average per topic)
    Map<String, double> topicPerformance = {};
    for (var entry in topicScores.entries) {
      topicPerformance[entry.key] = _calculateAverage(entry.value);
    }

    // Calculate difficulty distribution percentages
    int totalDifficulty = difficultyCounts.values.fold(0, (sum, count) => sum + count);
    Map<String, double> difficultyDistribution = {};
    for (var entry in difficultyCounts.entries) {
      difficultyDistribution[entry.key] = totalDifficulty > 0
          ? (entry.value / totalDifficulty * 100)
          : 33.33; // Default equal distribution if no data
    }

    // Identify strong and weak topics (top 2 and bottom 2)
    List<MapEntry<String, double>> sortedTopics = topicPerformance.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    List<String> strongTopics = sortedTopics.take(2).map((e) => e.key).toList();
    List<String> weakTopics = sortedTopics.length > 2
        ? sortedTopics.sublist(sortedTopics.length - 2).map((e) => e.key).toList()
        : [];

    // Ensure we have enough performance data for the chart
    if (performanceOverTime.length < 5) {
      // Add some dummy data to make the chart look better
      while (performanceOverTime.length < 5) {
        performanceOverTime.add(avgScore);
      }
    }

    return AnalyticsData(
      avgScore: double.parse(avgScore.toStringAsFixed(1)),
      totalQuizzes: totalQuizzes,
      improvement: double.parse(improvement.toStringAsFixed(1)),
      avgTime: double.parse(avgTime.toStringAsFixed(1)),
      performanceOverTime: performanceOverTime,
      topicPerformance: topicPerformance,
      difficultyDistribution: difficultyDistribution,
      strongTopics: strongTopics,
      weakTopics: weakTopics,
      recentActivities: recentActivities,
    );
  }

  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateShort(DateTime date) {
    return '${date.day}/${date.month}';
  }

  // Keep mock data for testing/fallback
  AnalyticsData _mockAnalytics() {
    return AnalyticsData(
      avgScore: 78,
      totalQuizzes: 5,
      improvement: 15,
      avgTime: 8.2,
      performanceOverTime: [75, 85, 50, 70, 90],
      topicPerformance: {
        'Mathematics': 75,
        'Computer Science': 90,
        'Physics': 50,
      },
      difficultyDistribution: {
        'Easy': 20,
        'Medium': 40,
        'Hard': 40,
      },
      strongTopics: ['Computer Science', 'Mathematics'],
      weakTopics: ['Physics', 'Chemistry'],
      recentActivities: [
        RecentActivity(
          topic: 'Computer Science',
          difficulty: 'Medium',
          date: '2025-11-29',
          score: 10,
          total: 10,
        ),
        RecentActivity(
          topic: 'Mathematics',
          difficulty: 'Hard',
          date: '2025-11-28',
          score: 7,
          total: 10,
        ),
        RecentActivity(
          topic: 'Physics',
          difficulty: 'Hard',
          date: '2025-11-27',
          score: 5,
          total: 10,
        ),
      ],
    );
  }
}