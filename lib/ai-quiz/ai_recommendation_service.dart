import 'package:cloud_firestore/cloud_firestore.dart';

class AIRecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Adaptive AI recommendation for next quiz
  /// Returns: {'subject': 'Math', 'difficulty': 'Medium'}
  Future<Map<String, String>?> getRecommendation(String userId) async {
    // Step 1: Get all quiz results for the user
    final snapshot = await _firestore
        .collection('quiz_results')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    if (snapshot.docs.isEmpty) return null;

    // Step 2: Compute weighted scores per subject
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

      // Weight recent quizzes more heavily
      double weight = (totalQuizzes - i) / totalQuizzes; // Recent quizzes = higher weight

      weightedScores[subject] = (weightedScores[subject] ?? 0) + percentage * weight;
      attempts[subject] = (attempts[subject] ?? 0) + weight.toInt();
    }

    // Step 3: Calculate weighted average per subject
    weightedScores.forEach((key, value) {
      weightedScores[key] = value / (attempts[key] ?? 1);
    });

    // Step 4: Identify weakest subject
    String weakestSubject = weightedScores.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
    double lowestAvg = weightedScores[weakestSubject]!;

    // Step 5: Predict difficulty adaptively
    String predictedDifficulty;
    if (lowestAvg < 50) {
      predictedDifficulty = 'Easy';
    } else if (lowestAvg < 75) {
      predictedDifficulty = 'Medium';
    } else {
      predictedDifficulty = 'Hard';
    }

    // Optional: you can also add randomness for exploration
    // e.g., occasionally pick the second weakest subject

    return {
      'subject': weakestSubject,
      'difficulty': predictedDifficulty,
    };
  }
}
