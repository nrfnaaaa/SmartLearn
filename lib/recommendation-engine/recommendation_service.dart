import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'recommendation_model.dart';

class RecommendationService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<QuizRecommendation?> getRecommendation() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final snapshot = await _firestore
        .collection('quiz_results')
        .doc(user.uid)
        .collection('attempts')
        .orderBy('timestamp', descending: true)
        .limit(5)
        .get();

    if (snapshot.docs.isEmpty) {
      return QuizRecommendation(
        topic: 'Mathematics',
        difficulty: 'Easy',
        reason: 'No previous attempts found',
      );
    }

    Map<String, double> topicScores = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final topic = data['topic'];
      final score = data['score'];
      final total = data['total'];

      double accuracy = score / total;
      topicScores[topic] = (topicScores[topic] ?? 0) + accuracy;
    }

    String weakestTopic = topicScores.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;

    return QuizRecommendation(
      topic: weakestTopic,
      difficulty: 'Medium',
      reason: 'Based on past performance',
    );
  }
}
