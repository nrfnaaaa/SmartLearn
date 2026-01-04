import 'package:cloud_firestore/cloud_firestore.dart';
import 'quiz_question_model.dart';

class QuizService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<QuizQuestion>> fetchQuestions(String quizId) async {
    final snapshot = await _db
        .collection('quizzes')
        .doc(quizId)
        .collection('questions')
        .get();

    return snapshot.docs
        .map((doc) => QuizQuestion.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<void> saveResult({
    required String quizId,
    required int score,
    required int total,
  }) async {
    await _db.collection('quiz_results').add({
      'quizId': quizId,
      'score': score,
      'total': total,
      'percentage': (score / total) * 100,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
