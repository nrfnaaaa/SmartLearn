import 'package:cloud_firestore/cloud_firestore.dart';

class AIRecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, String>?> getRecommendation(String userId) async {
    final snapshot = await _firestore
        .collection('quiz_results')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    if (snapshot.docs.isEmpty) return null;

    Map<String, double> weightedScores = {};
    Map<String, int> attempts = {};

    int totalQuizzes = snapshot.docs.length;

    for (int i = 0; i < totalQuizzes; i++) {
      final doc = snapshot.docs[i];
      final data = doc.data();
      final subject = data['subject'] as String;
      final percentage = (data['score'] as num).toDouble() /
          (data['total'] as num).toDouble() *
          100;

      double weight = (totalQuizzes - i) / totalQuizzes; // Recent quizzes = higher weight

      weightedScores[subject] = (weightedScores[subject] ?? 0) + percentage * weight;
      attempts[subject] = (attempts[subject] ?? 0) + weight.toInt();
    }

    weightedScores.forEach((key, value) {
      weightedScores[key] = value / (attempts[key] ?? 1);
    });

    String weakestSubject = weightedScores.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
    double lowestAvg = weightedScores[weakestSubject]!;

    String predictedDifficulty;
    if (lowestAvg < 50) {
      predictedDifficulty = 'Easy';
    } else if (lowestAvg < 75) {
      predictedDifficulty = 'Medium';
    } else {
      predictedDifficulty = 'Hard';
    }

    return {
      'subject': weakestSubject,
      'difficulty': predictedDifficulty,
    };
  }
}