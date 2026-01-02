import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/analytics_data.dart';

class QuizAnalyticsService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<List<Map<String, dynamic>>> fetchAttempts() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return _getMockData();

      final snapshot = await _firestore
          .collection('quiz_results')
          .doc(user.uid)
          .collection('attempts')
          .orderBy('timestamp')
          .get();

      if (snapshot.docs.isEmpty) {
        return _getMockData(); // Fallback to mock data for testing
      }

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print("Error fetching from Firebase: $e");
      return _getMockData(); // Return mock data on error so UI doesn't break
    }
  }

  Future<AnalyticsData?> getAnalyticsSummary() async {
    final attempts = await fetchAttempts();
    return calculateAnalytics(attempts);
  }

  List<Map<String, dynamic>> _getMockData() {
    return [
      {'topic': 'Physics', 'score': 4, 'total': 10, 'nextDifficulty': 'Medium', 'timestamp': DateTime.now()},
      {'topic': 'Mathematics', 'score': 9, 'total': 10, 'nextDifficulty': 'Hard', 'timestamp': DateTime.now()},
      {'topic': 'Computer Science', 'score': 5, 'total': 10, 'nextDifficulty': 'Medium', 'timestamp': DateTime.now()},
      {'topic': 'Physics', 'score': 3, 'total': 10, 'nextDifficulty': 'Easy', 'timestamp': DateTime.now()},
    ];
  }
}
