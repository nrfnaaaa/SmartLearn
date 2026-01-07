import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ai-quiz/quiz_question_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUid => _auth.currentUser?.uid ?? '';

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
          correctAnswer: int.parse(data['correctAnswer'].toString()), // ✅ FIX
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
      final userUid = currentUid;
      if (userUid.isEmpty) throw Exception('User not signed in');

      final data = {
        'userId': userId, // usually email or user identifier
        'userUid': userUid, // required by Firestore rules
        'subject': subject,
        'difficulty': difficulty,
        'score': score,
        'total': total,
        'percentage': ((score / total) * 100).round(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('Saving quiz result with data: $data'); // debug

      await _db.collection('quiz_results').add(data);

      print('✅ Quiz result saved');
    } catch (e) {
      print('❌ ERROR SAVING QUIZ RESULT: $e');
    }
  }

  /// 🔹 CREATE QUIZ QUESTION
  Future<void> createQuizQuestion(QuizQuestion question) async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) throw Exception('User not signed in');

      final data = {
        'question': question.question,
        'options': question.options,
        'correctAnswer': question.correctAnswer,
        'subject': question.subject,
        'difficulty': question.difficulty,
        'lecturerId': uid, // required by Firestore rules
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('Creating quiz question: $data'); // debug

      await _db.collection('quiz_questions').add(data);

      print('✅ Quiz question created');
    } catch (e) {
      print('❌ ERROR CREATING QUIZ QUESTION: $e');
    }
  }

  /// 🔹 UPDATE QUIZ QUESTION
  Future<void> updateQuizQuestion(String questionId, Map<String, dynamic> updates) async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) throw Exception('User not signed in');

      updates['lecturerId'] = uid; // ensure rules pass

      print('Updating quiz question $questionId with $updates');

      await _db.collection('quiz_questions').doc(questionId).update(updates);

      print('✅ Quiz question updated');
    } catch (e) {
      print('❌ ERROR UPDATING QUIZ QUESTION: $e');
    }
  }

  /// 🔹 UPLOAD LEARNING MATERIAL
  Future<void> uploadLearningMaterial(Map<String, dynamic> materialData) async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) throw Exception('User not signed in');

      final data = {
        ...materialData,
        'uploadedById': uid, // required by rules
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('Uploading learning material: $data');

      await _db.collection('learning_materials').add(data);

      print('✅ Learning material uploaded');
    } catch (e) {
      print('❌ ERROR UPLOADING MATERIAL: $e');
    }
  }

  /// 🔹 SEND NOTIFICATION (Lecturer)
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) throw Exception('User not signed in');

      final data = {
        'lecturerId': uid,
        'user_id': userId,
        'title': title,
        'message': message,
        'read': false,
        'created_at': FieldValue.serverTimestamp(),
      };

      print('Sending notification: $data');

      await _db.collection('notifications').add(data);

      print('✅ Notification sent');
    } catch (e) {
      print('❌ ERROR SENDING NOTIFICATION: $e');
    }
  }
}
