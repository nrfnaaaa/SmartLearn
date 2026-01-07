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
      subject = subject.trim();
      difficulty = difficulty.trim();

      final snapshot = await _db
          .collection('quiz_questions')
          .where('subject', isEqualTo: subject)
          .where('difficulty', isEqualTo: difficulty)
          .get();

      return snapshot.docs.map<QuizQuestion>((doc) {
        final data = doc.data();

        return QuizQuestion(
          id: doc.id,
          // ✅ handle both 'question' and 'questions'
          question: (data['question'] ?? data['questions'] ?? '').toString(),
          options: data['options'] != null
              ? List<String>.from(data['options'])
              : [],
          correctAnswer: int.tryParse(data['correctAnswer']?.toString() ?? '0') ?? 0,
          subject: (data['subject'] ?? '').toString(),
          difficulty: (data['difficulty'] ?? '').toString(),
          lecturerId: (data['lecturerId'] ?? '').toString(),
        );
      }).toList();
    } catch (e) {
      print('❌ ERROR FETCHING QUESTIONS: $e');
      return [];
    }
  }


  /// 🔹 GET ALL UNIQUE SUBJECTS
  Future<List<String>> getSubjects() async {
    try {
      final snapshot = await _db.collection('quiz_questions').get();
      final subjects = snapshot.docs
          .map((doc) => (doc['subject'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList();
      subjects.sort(); // optional alphabetical order
      return subjects;
    } catch (e) {
      print('❌ ERROR FETCHING SUBJECTS: $e');
      return [];
    }
  }

  /// 🔹 GET USER AVERAGE SCORES PER SUBJECT
  Future<Map<String, double>> getUserAverageScores(String userId) async {
    try {
      final snapshot = await _db
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .get();

      Map<String, List<double>> scores = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final subject = (data['subject'] ?? '').toString();
        final percentage = (data['percentage'] as num?)?.toDouble() ?? 0.0;

        if (subject.isEmpty) continue;

        if (!scores.containsKey(subject)) {
          scores[subject] = [];
        }
        scores[subject]!.add(percentage);
      }

      // Compute average per subject
      Map<String, double> avgScores = {};
      scores.forEach((key, list) {
        final sum = list.fold(0.0, (prev, e) => prev + e);
        avgScores[key] = sum / list.length;
      });

      return avgScores;
    } catch (e) {
      print('❌ ERROR FETCHING USER AVERAGE SCORES: $e');
      return {};
    }
  }

  /// 🔹 SAVE QUIZ RESULT
  Future<void> saveQuizResult({
    required String userId,
    required String subject,
    required String difficulty,
    required int score,
    required int total,
    bool isAIMode = false,
  }) async {
    try {
      final userUid = currentUid;
      if (userUid.isEmpty) throw Exception('User not signed in');

      final data = {
        'userId': userId,
        'userUid': userUid,
        'subject': subject.trim(),
        'difficulty': difficulty.trim(),
        'score': score,
        'total': total,
        'percentage': ((score / total) * 100).round(),
        'isAIMode': isAIMode,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _db.collection('quiz_results').add(data);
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
        'subject': question.subject.trim(),
        'difficulty': question.difficulty.trim(),
        'lecturerId': uid,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _db.collection('quiz_questions').add(data);
    } catch (e) {
      print('❌ ERROR CREATING QUIZ QUESTION: $e');
    }
  }

  /// 🔹 UPDATE QUIZ QUESTION
  Future<void> updateQuizQuestion(String questionId, Map<String, dynamic> updates) async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) throw Exception('User not signed in');

      updates['lecturerId'] = uid;

      await _db.collection('quiz_questions').doc(questionId).update(updates);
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
        'uploadedById': uid,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _db.collection('learning_materials').add(data);
    } catch (e) {
      print('❌ ERROR UPLOADING MATERIAL: $e');
    }
  }

  /// 🔹 SEND NOTIFICATION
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

      await _db.collection('notifications').add(data);
    } catch (e) {
      print('❌ ERROR SENDING NOTIFICATION: $e');
    }
  }

  /// 🔹 GET AI RECOMMENDATION
  Future<Map<String, dynamic>> getAIRecommendation(String userId) async {
    try {
      final snapshot = await _db
          .collection('ai_recommendations')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        // Default recommendation if none exists
        return {
          'subject': 'Physics',
          'recommendedDifficulty': 'Medium',
          'averageScore': 70.0,
          'priority': 'MEDIUM',
          'targetScore': 80,
          'description': 'We recommend practicing Physics at Medium difficulty.',
        };
      }

      return snapshot.docs.first.data();
    } catch (e) {
      print('❌ ERROR FETCHING AI RECOMMENDATION: $e');
      return {
        'subject': 'Physics',
        'recommendedDifficulty': 'Medium',
        'averageScore': 70.0,
        'priority': 'MEDIUM',
        'targetScore': 80,
        'description': 'We recommend practicing Physics at Medium difficulty.',
      };
    }
  }
}
