import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../learning_materials/models.dart';

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= SAVE FCM TOKEN =================
  Future<void> saveFcmToken(String uid) async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await _firestore.collection('users').doc(uid).update({
          'fcmToken': fcmToken,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('✅ FCM token saved for user $uid: $fcmToken');
      }
    } catch (e) {
      print('❌ Error saving FCM token: $e');
    }
  }

  // ================= LOGIN =================
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        throw Exception('User document not found in Firestore');
      }

      final data = doc.data()!;
      final appUser = AppUser.fromMap(data);

      // Automatically save FCM token if student
      if (appUser.isStudent) {
        await saveFcmToken(uid);
      }

      return appUser;
    } catch (e) {
      print('❌ Login error: $e');
      rethrow;
    }
  }

  // Add this inside your AuthService class
  Future<AppUser> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      print('🔐 AuthService: Starting registration for $email');

      // 1. Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = userCredential.user!.uid;
      print('✅ Firebase Auth created user with UID: $uid');

      // 2. Create Firestore user document
      final userData = {
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role.trim(),
        'profileComplete': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('users').doc(uid).set(userData);
      print('✅ Firestore user document created at users/$uid');

      // 3. If Student, create corresponding student profile
      if (role.toLowerCase() == 'student') {
        final student = Student(
          id: uid,
          name: fullName.trim(),
          email: email.trim(),
          department: '',
          joinDate: DateTime.now(),
          status: 'Active',
          avgScore: 0,
          quizzesCompleted: 0,
          weakTopics: '',
          lastActive: 'Just now',
          profileImageUrl: null,
          lecturerId: '', // assign later
        );
        await _firestore.collection('students').doc(uid).set(student.toMap());
        print('✅ Firestore student document created at students/$uid');
      }

      // 4. Return AppUser
      return AppUser(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        role: role.trim(),
        profileComplete: false,
      );
    } catch (e) {
      print('❌ AuthService Registration error: $e');
      rethrow;
    }
  }


  // ================= LOGOUT =================
  Future<void> signOut() async => await _auth.signOut();

  // ================= GET CURRENT USER =================
  Future<AppUser?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      return AppUser.fromMap(data);
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // ================= UPDATE USER =================
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  // ================= USER DOCUMENT STREAM =================
  Stream<DocumentSnapshot> userDocumentStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // ================= USER AUTH STATE STREAM =================
  Stream<fb.User?> get authStateChanges {
    return _auth.authStateChanges();
  }

  // ================= PASSWORD RESET =================
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      print('Error sending password reset email: $e');
      rethrow;
    }
  }

  // ================= UPDATE EMAIL =================
  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await user.verifyBeforeUpdateEmail(newEmail.trim());
        await _firestore.collection('users').doc(user.uid).update({
          'email': newEmail.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        print('Error updating email: $e');
        rethrow;
      }
    }
  }

  // ================= UPDATE PASSWORD =================
  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await user.updatePassword(newPassword);
      } catch (e) {
        print('Error updating password: $e');
        rethrow;
      }
    }
  }

  // ================= DELETE ACCOUNT =================
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).delete();
        await _firestore.collection('students').doc(user.uid).delete(); // Delete student profile if exists
        await user.delete();
      } catch (e) {
        print('Error deleting account: $e');
        rethrow;
      }
    }
  }

  // ================= REAUTHENTICATE =================
  Future<void> reauthenticate(String email, String password) async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final credential = fb.EmailAuthProvider.credential(
          email: email.trim(),
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
      } catch (e) {
        print('Reauthentication error: $e');
        rethrow;
      }
    }
  }

  // ================= GET USER BY ID =================
  Future<AppUser?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data()!);
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // ================= CHECK IF USER EXISTS =================
  Future<bool> userExists(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      print('Error checking if user exists: $e');
      return false;
    }
  }

  // ================= LISTEN TO USER CHANGES =================
  Stream<AppUser?> streamUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data()!);
    });
  }
}
