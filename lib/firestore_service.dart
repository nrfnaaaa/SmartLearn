import 'package:cloud_firestore/cloud_firestore.dart';
import 'ai-quiz/quiz_question_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /* =========================================================
   * 🔹 GET QUIZ QUESTIONS (BY SUBJECT & DIFFICULTY)
   * ========================================================= */
  Future<List<QuizQuestion>> getQuestions(
      String subject,
      String difficulty,
      ) async {
    try {
      final snapshot = await _db
          .collection('questions')
          .where('subject', isEqualTo: subject)
          .where('difficulty', isEqualTo: difficulty)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();

        return QuizQuestion(
          id: doc.id,
          question: data['question'] as String,
          options: List<String>.from(data['options']),
          correctAnswer: data['correctAnswer'] as int,
          subject: data['subject'] as String,
          difficulty: data['difficulty'] as String,
        );
      }).toList();
    } catch (e) {
      print('❌ ERROR FETCH QUESTIONS: $e');
      return [];
    }
  }

  /* =========================================================
   * 🔹 SAVE QUIZ RESULT
   * ========================================================= */
  Future<void> saveQuizResult({
    required String userId,
    required String subject,
    required String difficulty,
    required int score,
    required int total,
  }) async {
    try {
      await _db.collection('quiz_results').add({
        'userId': userId,
        'subject': subject,
        'difficulty': difficulty,
        'score': score,
        'total': total,
        'percentage': ((score / total) * 100).round(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ Quiz result saved');
    } catch (e) {
      print('❌ ERROR SAVE QUIZ RESULT: $e');
    }
  }

  /* =========================================================
   * 🤖 AI RECOMMENDATION (EXPLAINABLE)
   * ========================================================= */
  Future<Map<String, dynamic>> getAIRecommendation(
      String userId,
      ) async {
    try {
      final snapshot = await _db
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        throw Exception('No quiz history found');
      }

      /// 🔹 Collect scores by subject
      final Map<String, List<int>> subjectScores = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final subject = data['subject'] as String;
        final percentage = data['percentage'] as int;

        subjectScores.putIfAbsent(subject, () => []);
        subjectScores[subject]!.add(percentage);
      }

      /// 🔹 Find weakest subject (lowest average)
      String weakestSubject = '';
      int lowestAverage = 101;

      subjectScores.forEach((subject, scores) {
        final avg =
            scores.reduce((a, b) => a + b) ~/ scores.length;

        if (avg < lowestAverage) {
          lowestAverage = avg;
          weakestSubject = subject;
        }
      });

      /// 🔹 Decide difficulty
      String recommendedDifficulty;
      if (lowestAverage < 60) {
        recommendedDifficulty = 'Easy';
      } else if (lowestAverage < 80) {
        recommendedDifficulty = 'Medium';
      } else {
        recommendedDifficulty = 'Hard';
      }

      /// 🔹 Fetch recommended questions
      final questions = await getQuestions(
        weakestSubject,
        recommendedDifficulty,
      );

      return {
        'subject': weakestSubject,
        'difficulty': recommendedDifficulty,
        'averageScore': lowestAverage,
        'questions': questions,
      };
    } catch (e) {
      print('❌ ERROR AI RECOMMENDATION: $e');
      rethrow;
    }
  }
}
