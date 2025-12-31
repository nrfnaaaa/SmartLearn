import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current Firebase user
  User? get currentUser => _auth.currentUser;

  // Stream of user authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // ================= REGISTRATION =================
  Future<Map<String, dynamic>> registerWithEmailAndPassword(
      String email,
      String password,
      String fullName,
      String role, {
        String? department,
        String? studentId,
      }) async {
    try {
      print('Starting registration for: $email');

      // 1. Create user in Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      print('Firebase Auth successful. UID: $uid');

      // 2. Store basic user data in Firestore users collection
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'profileComplete': false,
      });

      print('Basic user document created');

      // 3. Create role-specific document
      if (role.toLowerCase() == 'lecturer') {
        await _createLecturerProfile(
          uid: uid,
          email: email,
          fullName: fullName,
          department: department ?? 'Computer Science',
        );
      } else if (role.toLowerCase() == 'student') {
        await _createStudentProfile(
          uid: uid,
          email: email,
          fullName: fullName,
          studentId: studentId ?? '',
        );
      }

      // 4. Get the complete user data
      final userData = await _getCompleteUserData(uid);

      return {
        'user': userCredential.user,
        'userData': userData,
        'role': role.toLowerCase(),
        'lecturer': role.toLowerCase() == 'lecturer' ? await _getLecturerData(uid) : null,
        'student': role.toLowerCase() == 'student' ? await _getStudentData(uid) : null,
      };
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during registration: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during registration: $e');
      rethrow;
    }
  }

  // ================= CREATE LECTURER PROFILE =================
  Future<void> _createLecturerProfile({
    required String uid,
    required String email,
    required String fullName,
    required String department,
  }) async {
    try {
      await _firestore.collection('lecturers').doc(uid).set({
        'uid': uid,
        'name': fullName.trim(),
        'email': email.trim(),
        'department': department.trim(),
        'joinDate': FieldValue.serverTimestamp(),
        'materialsCount': 0,
        'questionsCount': 0,
        'studentsCount': 0,
        'totalDownloads': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('Lecturer profile created for UID: $uid');
    } catch (e) {
      print('Error creating lecturer profile: $e');
      rethrow;
    }
  }

  // ================= CREATE STUDENT PROFILE =================
  Future<void> _createStudentProfile({
    required String uid,
    required String email,
    required String fullName,
    required String studentId,
  }) async {
    try {
      await _firestore.collection('students').doc(uid).set({
        'uid': uid,
        'name': fullName.trim(),
        'email': email.trim(),
        'studentId': studentId.trim(),
        'level': 1,
        'points': 0,
        'totalStudyTime': 0, // in minutes
        'averageScore': 0,
        'bestStreak': 0,
        'topicsMastered': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('Student profile created for UID: $uid');
    } catch (e) {
      print('Error creating student profile: $e');
      rethrow;
    }
  }

  // ================= LOGIN =================
  Future<Map<String, dynamic>> signInWithEmailAndPassword(
      String email,
      String password,
      ) async {
    try {
      print('Attempting login for: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      print('Login successful for UID: $uid');

      // Get complete user data including role-specific data
      final userData = await _getCompleteUserData(uid);
      final role = userData['role']?.toString().toLowerCase() ?? 'student';

      Map<String, dynamic>? lecturerData;
      Map<String, dynamic>? studentData;

      if (role == 'lecturer') {
        lecturerData = await _getLecturerData(uid);
      } else if (role == 'student') {
        studentData = await _getStudentData(uid);
      }

      return {
        'user': userCredential.user,
        'userData': userData,
        'role': role,
        'lecturer': lecturerData,
        'student': studentData,
      };
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during login: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during login: $e');
      rethrow;
    }
  }

  // ================= GET COMPLETE USER DATA =================
  Future<Map<String, dynamic>> _getCompleteUserData(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        throw Exception('User document not found');
      }

      Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;

      // Check role and get additional data
      final role = data['role']?.toString().toLowerCase() ?? 'student';

      if (role == 'lecturer') {
        final lecturerData = await _getLecturerData(uid);
        data.addAll(lecturerData);
      } else if (role == 'student') {
        final studentData = await _getStudentData(uid);
        data.addAll(studentData);
      }

      return data;
    } catch (e) {
      print('Error getting complete user data: $e');
      rethrow;
    }
  }

  // ================= GET LECTURER DATA =================
  Future<Map<String, dynamic>> _getLecturerData(String uid) async {
    try {
      DocumentSnapshot lecturerDoc = await _firestore.collection('lecturers').doc(uid).get();

      if (!lecturerDoc.exists) {
        // Create default lecturer profile if not exists
        final userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          await _createLecturerProfile(
            uid: uid,
            email: userData['email'] ?? '',
            fullName: userData['fullName'] ?? '',
            department: 'Computer Science',
          );
          lecturerDoc = await _firestore.collection('lecturers').doc(uid).get();
        } else {
          throw Exception('User document not found');
        }
      }

      final data = lecturerDoc.data() as Map<String, dynamic>;

      // Format join date for display
      if (data['joinDate'] != null) {
        final joinDate = (data['joinDate'] as Timestamp).toDate();
        final months = ['January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'];
        data['formattedJoinDate'] = '${months[joinDate.month - 1]} ${joinDate.year}';
      } else {
        data['formattedJoinDate'] = 'N/A';
      }

      return data;
    } catch (e) {
      print('Error getting lecturer data: $e');
      return {
        'department': 'Computer Science',
        'joinDate': FieldValue.serverTimestamp(),
        'formattedJoinDate': 'N/A',
        'materialsCount': 0,
        'questionsCount': 0,
        'studentsCount': 0,
        'totalDownloads': 0,
      };
    }
  }

  // ================= GET STUDENT DATA =================
  Future<Map<String, dynamic>> _getStudentData(String uid) async {
    try {
      DocumentSnapshot studentDoc = await _firestore.collection('students').doc(uid).get();

      if (!studentDoc.exists) {
        // Create default student profile if not exists
        final userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          await _createStudentProfile(
            uid: uid,
            email: userData['email'] ?? '',
            fullName: userData['fullName'] ?? '',
            studentId: '',
          );
          studentDoc = await _firestore.collection('students').doc(uid).get();
        } else {
          throw Exception('User document not found');
        }
      }

      return studentDoc.data() as Map<String, dynamic>;
    } catch (e) {
      print('Error getting student data: $e');
      return {
        'studentId': '',
        'level': 1,
        'points': 0,
        'totalStudyTime': 0,
        'averageScore': 0,
        'bestStreak': 0,
        'topicsMastered': 0,
      };
    }
  }

  // ================= UPDATE LECTURER DATA =================
  Future<void> updateLecturerData(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('lecturers').doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('Lecturer data updated successfully');
    } catch (e) {
      print('Error updating lecturer data: $e');
      rethrow;
    }
  }

  // ================= UPDATE STUDENT DATA =================
  Future<void> updateStudentData(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('students').doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('Student data updated successfully');
    } catch (e) {
      print('Error updating student data: $e');
      rethrow;
    }
  }

  // ================= GET CURRENT LECTURER DATA =================
  Future<Map<String, dynamic>?> getCurrentLecturerData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      return await _getLecturerData(user.uid);
    } catch (e) {
      print('Error getting current lecturer data: $e');
      return null;
    }
  }

  // ================= GET CURRENT STUDENT DATA =================
  Future<Map<String, dynamic>?> getCurrentStudentData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      return await _getStudentData(user.uid);
    } catch (e) {
      print('Error getting current student data: $e');
      return null;
    }
  }

  // ================= INCREMENT LECTURER STATS =================
  Future<void> incrementLecturerStats({
    required String uid,
    int? materialsCount,
    int? questionsCount,
    int? studentsCount,
    int? totalDownloads,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (materialsCount != null) {
        updateData['materialsCount'] = FieldValue.increment(materialsCount);
      }
      if (questionsCount != null) {
        updateData['questionsCount'] = FieldValue.increment(questionsCount);
      }
      if (studentsCount != null) {
        updateData['studentsCount'] = FieldValue.increment(studentsCount);
      }
      if (totalDownloads != null) {
        updateData['totalDownloads'] = FieldValue.increment(totalDownloads);
      }

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('lecturers').doc(uid).update(updateData);
      print('Lecturer stats incremented successfully');
    } catch (e) {
      print('Error incrementing lecturer stats: $e');
      rethrow;
    }
  }

  // ================= INCREMENT STUDENT STATS =================
  Future<void> incrementStudentStats({
    required String uid,
    int? points,
    int? studyTime,
    int? averageScore,
    int? bestStreak,
    int? topicsMastered,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (points != null) {
        updateData['points'] = FieldValue.increment(points);
      }
      if (studyTime != null) {
        updateData['totalStudyTime'] = FieldValue.increment(studyTime);
      }
      if (averageScore != null) {
        // This would need more complex logic for average calculation
        updateData['averageScore'] = averageScore;
      }
      if (bestStreak != null) {
        updateData['bestStreak'] = bestStreak;
      }
      if (topicsMastered != null) {
        updateData['topicsMastered'] = FieldValue.increment(topicsMastered);
      }

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('students').doc(uid).update(updateData);
      print('Student stats incremented successfully');
    } catch (e) {
      print('Error incrementing student stats: $e');
      rethrow;
    }
  }

  // ================= GET LECTURER DEPARTMENT =================
  Future<String> getLecturerDepartment(String uid) async {
    try {
      final lecturerData = await _getLecturerData(uid);
      return lecturerData['department'] ?? 'Computer Science';
    } catch (e) {
      print('Error getting lecturer department: $e');
      return 'Computer Science';
    }
  }

  // ================= GET STUDENT LEVEL =================
  Future<int> getStudentLevel(String uid) async {
    try {
      final studentData = await _getStudentData(uid);
      return studentData['level'] ?? 1;
    } catch (e) {
      print('Error getting student level: $e');
      return 1;
    }
  }

  // ================= GET STUDENT POINTS =================
  Future<int> getStudentPoints(String uid) async {
    try {
      final studentData = await _getStudentData(uid);
      return studentData['points'] ?? 0;
    } catch (e) {
      print('Error getting student points: $e');
      return 0;
    }
  }

  // Keep all your existing methods below (they remain the same)
  // ================= LOGOUT =================
  Future<void> signOut() async {
    try {
      print('Logging out user: ${_auth.currentUser?.email}');
      await _auth.signOut();
      print('Logout successful');
    } catch (e) {
      print('Error during logout: $e');
      rethrow;
    }
  }

  // ================= GET USER DATA =================
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      print('Fetching user data for UID: $uid');

      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        print('User data retrieved successfully');
        return data;
      } else {
        print('No user document found for UID: $uid');
        return null;
      }
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // ================= GET CURRENT USER DATA =================
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) {
      print('No user is currently logged in');
      return null;
    }
    return await getUserData(user.uid);
  }

  // ... Keep all your other existing methods (updateUserData, deleteUserAccount, etc.)
  // They should work as before

  // ================= CHECK IF CURRENT USER IS LECTURER =================
  Future<bool> isCurrentUserLecturer() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userData = await getCurrentUserData();
      final role = userData?['role']?.toString().toLowerCase();
      return role == 'lecturer';
    } catch (e) {
      print('Error checking if user is lecturer: $e');
      return false;
    }
  }

  // ================= CHECK IF CURRENT USER IS STUDENT =================
  Future<bool> isCurrentUserStudent() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userData = await getCurrentUserData();
      final role = userData?['role']?.toString().toLowerCase();
      return role == 'student';
    } catch (e) {
      print('Error checking if user is student: $e');
      return false;
    }
  }

  // ================= STREAM FOR LECTURER DATA =================
  Stream<DocumentSnapshot> getLecturerDocumentStream(String uid) {
    return _firestore.collection('lecturers').doc(uid).snapshots();
  }

  // ================= STREAM FOR STUDENT DATA =================
  Stream<DocumentSnapshot> getStudentDocumentStream(String uid) {
    return _firestore.collection('students').doc(uid).snapshots();
  }

  // ================= GET CURRENT LECTURER STREAM =================
  Stream<DocumentSnapshot>? getCurrentLecturerDocumentStream() {
    final user = _auth.currentUser;
    if (user == null) return null;

    return getLecturerDocumentStream(user.uid);
  }

  // ================= GET CURRENT STUDENT STREAM =================
  Stream<DocumentSnapshot>? getCurrentStudentDocumentStream() {
    final user = _auth.currentUser;
    if (user == null) return null;

    return getStudentDocumentStream(user.uid);
  }
}