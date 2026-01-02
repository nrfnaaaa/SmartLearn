import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/learning_materials/models.dart';

class StudentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'students';

  // Add a new student
  Future<void> addStudent(Student student) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(student.id)
          .set(student.toMap());
    } catch (e) {
      print('Error adding student: $e');
      rethrow;
    }
  }

  // Get all students for a specific lecturer
  Stream<List<Student>> getStudentsByLecturer(String lecturerId) {
    return _firestore
        .collection(collectionName)
        .where('lecturerId', isEqualTo: lecturerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();
    });
  }

  // Get student by ID
  Future<Student?> getStudent(String studentId) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(studentId).get();
      if (doc.exists) {
        return Student.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting student: $e');
      return null;
    }
  }

  // Update student
  Future<void> updateStudent(Student student) async {
    try {
      await _firestore
          .collection(collectionName)
          .doc(student.id)
          .update(student.toMap());
    } catch (e) {
      print('Error updating student: $e');
      rethrow;
    }
  }

  // Delete student
  Future<void> deleteStudent(String studentId) async {
    try {
      await _firestore.collection(collectionName).doc(studentId).delete();
    } catch (e) {
      print('Error deleting student: $e');
      rethrow;
    }
  }

  // Search students by name or email
  Stream<List<Student>> searchStudents(String query, String lecturerId) {
    if (query.isEmpty) {
      return getStudentsByLecturer(lecturerId);
    }

    return _firestore
        .collection(collectionName)
        .where('lecturerId', isEqualTo: lecturerId)
        .snapshots()
        .map((snapshot) {
      final lowerQuery = query.toLowerCase();
      return snapshot.docs
          .where((doc) {
        final student = Student.fromFirestore(doc);
        return student.name.toLowerCase().contains(lowerQuery) ||
            student.email.toLowerCase().contains(lowerQuery);
      })
          .map((doc) => Student.fromFirestore(doc))
          .toList();
    });
  }

  // Update student's average score
  Future<void> updateStudentScore(String studentId, int newScore, int newQuizzes) async {
    try {
      await _firestore.collection(collectionName).doc(studentId).update({
        'avgScore': newScore,
        'quizzesCompleted': newQuizzes,
        'lastActive': _getTimeAgo(DateTime.now()),
      });
    } catch (e) {
      print('Error updating student score: $e');
      rethrow;
    }
  }

  // Update student's weak topics
  Future<void> updateWeakTopics(String studentId, String weakTopics) async {
    try {
      await _firestore.collection(collectionName).doc(studentId).update({
        'weakTopics': weakTopics,
      });
    } catch (e) {
      print('Error updating weak topics: $e');
      rethrow;
    }
  }

  // Toggle student status
  Future<void> toggleStudentStatus(String studentId, String currentStatus) async {
    try {
      final newStatus = currentStatus == 'Active' ? 'Inactive' : 'Active';
      await _firestore.collection(collectionName).doc(studentId).update({
        'status': newStatus,
      });
    } catch (e) {
      print('Error toggling student status: $e');
      rethrow;
    }
  }

  // Helper method to get time ago string
  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    if (difference.inDays < 30) return '${(difference.inDays / 7).floor()}w ago';
    if (difference.inDays < 365) return '${(difference.inDays / 30).floor()}mo ago';
    return '${(difference.inDays / 365).floor()}y ago';
  }

  // Calculate class statistics
  Future<Map<String, dynamic>> getClassStatistics(String lecturerId) async {
    try {
      final querySnapshot = await _firestore
          .collection(collectionName)
          .where('lecturerId', isEqualTo: lecturerId)
          .get();

      final students = querySnapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();

      if (students.isEmpty) {
        return {
          'totalStudents': 0,
          'classAverage': 0,
          'totalQuizzes': 0,
          'activeToday': 0,
        };
      }

      final totalStudents = students.length;
      final classAverage = students.map((s) => s.avgScore).reduce((a, b) => a + b) ~/ totalStudents;
      final totalQuizzes = students.map((s) => s.quizzesCompleted).reduce((a, b) => a + b);

      // Count students active today (lastActive contains 'h ago' or 'Just now')
      final activeToday = students.where((student) {
        return student.lastActive.contains('h ago') ||
            student.lastActive.contains('m ago') ||
            student.lastActive == 'Just now';
      }).length;

      return {
        'totalStudents': totalStudents,
        'classAverage': classAverage,
        'totalQuizzes': totalQuizzes,
        'activeToday': activeToday,
      };
    } catch (e) {
      print('Error getting class statistics: $e');
      return {
        'totalStudents': 0,
        'classAverage': 0,
        'totalQuizzes': 0,
        'activeToday': 0,
      };
    }
  }
}