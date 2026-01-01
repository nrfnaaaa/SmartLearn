import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizStorageService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> saveQuizResult({
    required String topic,
    required int score,
    required int total,
    required String nextDifficulty,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('quiz_results')
        .doc(user.uid)
        .collection('attempts')
        .add({
      'topic': topic,
      'score': score,
      'total': total,
      'nextDifficulty': nextDifficulty,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
