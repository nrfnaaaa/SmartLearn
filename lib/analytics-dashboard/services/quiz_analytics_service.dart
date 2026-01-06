import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/analytics_data.dart';

class QuizAnalyticsService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<AnalyticsData> fetchAnalytics() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return _mockAnalytics();
      }

      final snapshot = await _firestore
          .collection('quiz_results')
          .doc(user.uid)
          .collection('attempts')
          .orderBy('timestamp')
          .get();

      if (snapshot.docs.isEmpty) {
        return _mockAnalytics();
      }

      // 🔥 Replace mock logic here later when Firestore schema is final
      return _mockAnalytics();
    } catch (e) {
      return _mockAnalytics();
    }
  }

  // DELETE THIS WHEN DATABASE IS READY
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
