import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../learning_materials/models.dart'; // Make sure AppUser is in this path

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= REGISTER =================
  Future<AppUser> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      print('🔐 AuthService: Starting registration for $email');
      print('📝 Creating Firebase Auth user...');

      // 1. Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      print('✅ Firebase Auth created user with UID: $uid');

      // 2. Create user document in Firestore
      final userData = {
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role.trim(),
        'profileComplete': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      print('📝 Creating Firestore document at: users/$uid');
      print('📄 Document data: $userData');

      await _firestore.collection('users').doc(uid).set(userData);

      print('✅ Firestore document created successfully!');

      return AppUser(
        uid: uid,
        fullName: fullName,
        email: email,
        role: role,
        profileComplete: false,
      );
    } catch (e) {
      print('❌ AuthService Registration error: ${e.toString()}');
      print('📊 Error type: ${e.runtimeType}');
      rethrow;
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
      return AppUser.fromMap(data);
    } catch (e) {
      print('Login error: $e');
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
        // Update email in Firestore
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
        // Delete user document from Firestore first
        await _firestore.collection('users').doc(user.uid).delete();
        // Then delete the auth account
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