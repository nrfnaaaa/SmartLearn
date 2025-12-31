import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lecturer.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get lecturer data
  Future<Lecturer?> getLecturer(String userId) async {
    try {
      final doc = await _firestore.collection('lecturers').doc(userId).get();
      if (doc.exists) {
        return Lecturer.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting lecturer: $e');
      return null;
    }
  }

  // Create or update lecturer
  Future<void> saveLecturer(Lecturer lecturer) async {
    try {
      await _firestore
          .collection('lecturers')
          .doc(lecturer.id)
          .set(lecturer.toFirestore());
    } catch (e) {
      print('Error saving lecturer: $e');
      throw e;
    }
  }

  // Update specific fields
  Future<void> updateLecturerStats({
    required String userId,
    int? materialsCount,
    int? questionsCount,
    int? studentsCount,
    int? totalDownloads,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (materialsCount != null) updateData['materialsCount'] = materialsCount;
      if (questionsCount != null) updateData['questionsCount'] = questionsCount;
      if (studentsCount != null) updateData['studentsCount'] = studentsCount;
      if (totalDownloads != null) updateData['totalDownloads'] = totalDownloads;

      await _firestore
          .collection('lecturers')
          .doc(userId)
          .update(updateData);
    } catch (e) {
      print('Error updating lecturer stats: $e');
      throw e;
    }
  }
}