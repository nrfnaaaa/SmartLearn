import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/analytics_data.dart';

class QuizAnalyticsService {
  [cite_start]final _firestore = FirebaseFirestore.instance; [cite: 41]
  [cite_start]final _auth = FirebaseAuth.instance; [cite: 41]

  Future<List<Map<String, dynamic>>> fetchAttempts() async {
  try {
  [cite_start]final user = _auth.currentUser; [cite: 42]
  if (user == null) return [];

  [cite_start]// Matches the path used in QuizStorageService [cite: 52]
  final snapshot = await _firestore
      .collection('quiz_results')
      .doc(user.uid)
      .collection('attempts')
      .orderBy('timestamp', descending: true)
  [cite_start].get(); [cite: 43]

  [cite_start]return snapshot.docs.map((doc) => doc.data()).toList(); [cite: 45]
  } catch (e) {
  [cite_start]print("Error fetching results: $e"); [cite: 46]
  return [];
  }
  }
}