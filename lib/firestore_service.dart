import 'package:cloud_firestore/cloud_firestore.dart';
import 'ai-quiz/quiz_question_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔹 GET QUIZ QUESTIONS BY SUBJECT + DIFFICULTY
  Future<List<QuizQuestion>> getQuestions(String subject, String difficulty) async {
    try {
      final snapshot = await _db
          .collection('quiz_questions')
          .where('subject', isEqualTo: subject)
          .where('difficulty', isEqualTo: difficulty)
          .get();

      return snapshot.docs.map<QuizQuestion>((doc) {
        final data = doc.data();

        return QuizQuestion(
          id: doc.id,
          question: data['question'] as String,
          options: List<String>.from(data['options']),
          correctAnswer: data['correctAnswer'] as int,
          subject: data['subject'] as String,
          difficulty: data['difficulty'] as String,
          lecturerId: data['lecturerId'] as String,
        );
      }).toList();
    } catch (e) {
      print('❌ ERROR FETCHING QUESTIONS: $e');
      return [];
    }
  }

  /// 🔹 GET UNIQUE SUBJECTS
  Future<List<String>> getSubjects() async {
    try {
      final snapshot = await _db.collection('quiz_questions').get();
      final subjects = snapshot.docs
          .map((doc) => doc['subject'] as String)
          .toSet()
          .toList();

      print('Subjects fetched: $subjects'); // debug
      return subjects;
    } catch (e) {
      print('❌ ERROR FETCHING SUBJECTS: $e');
      return [];
    }
  }

  /// 🔹 SAVE QUIZ RESULT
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
      print('❌ ERROR SAVING QUIZ RESULT: $e');
    }
  }
}
