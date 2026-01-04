import 'package:cloud_firestore/cloud_firestore.dart';

class AIRecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Analyze quiz results & suggest next quiz
  Future<Map<String, String>?> getRecommendation(String userId) async {
    final snapshot = await _firestore
        .collection('quiz_results')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final Map<String, List<double>> subjectScores = {};

    for (final doc in snapshot.docs) {
      final data = doc.data();

      final subject = data['subject'] as String;
      final difficulty = data['difficulty'] as String;

      // ✅ SAFE CONVERSION
      final score = (data['score'] as num).toDouble();
      final total = (data['total'] as num).toDouble();
      final percentage = (score / total) * 100;

      subjectScores.putIfAbsent(subject, () => []);
      subjectScores[subject]!.add(percentage);
    }

    /// 🔹 Find weakest subject (lowest avg)
    String weakestSubject = subjectScores.keys.first;
    double lowestAvg = 100;

    subjectScores.forEach((subject, scores) {
      final avg =
          scores.reduce((a, b) => a + b) / scores.length;

      if (avg < lowestAvg) {
        lowestAvg = avg;
        weakestSubject = subject;
      }
    });

    /// 🔹 Decide difficulty
    String recommendedDifficulty;
    if (lowestAvg < 50) {
      recommendedDifficulty = 'Easy';
    } else if (lowestAvg < 75) {
      recommendedDifficulty = 'Medium';
    } else {
      recommendedDifficulty = 'Hard';
    }

    return {
      'subject': weakestSubject,
      'difficulty': recommendedDifficulty,
    };
  }
}
