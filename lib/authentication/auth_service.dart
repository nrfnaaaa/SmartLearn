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
  Future<User?> registerWithEmailAndPassword(
      String email,
      String password,
      String fullName,
      String role,
      ) async {
    try {
      print('Starting registration for: $email');

      // 1. Create user in Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('Firebase Auth successful. UID: ${userCredential.user!.uid}');

      // 2. Store additional user data in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'profileComplete': false, // For future profile completion
      });

      print('Firestore document created for user: ${userCredential.user!.uid}');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during registration: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during registration: $e');
      rethrow;
    }
  }

  // ================= LOGIN =================
  Future<User?> signInWithEmailAndPassword(
      String email,
      String password,
      ) async {
    try {
      print('Attempting login for: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('Login successful for UID: ${userCredential.user!.uid}');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during login: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during login: $e');
      rethrow;
    }
  }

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

  // ================= CHECK IF USER EXISTS IN FIRESTORE =================
  Future<bool> userExistsInFirestore(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      print('Error checking user existence: $e');
      return false;
    }
  }

  // ================= UPDATE USER DATA =================
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      print('Updating user data for UID: $uid');

      await _firestore.collection('users').doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('User data updated successfully');
    } on FirebaseException catch (e) {
      print('FirebaseException during update: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error updating user data: $e');
      rethrow;
    }
  }

  // ================= UPDATE CURRENT USER DATA =================
  Future<void> updateCurrentUserData(Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No user is currently logged in');
    }
    return await updateUserData(user.uid, data);
  }

  // ================= DELETE USER ACCOUNT =================
  Future<void> deleteUserAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }

      print('Deleting account for UID: ${user.uid}');

      // 1. Delete from Firestore
      await _firestore.collection('users').doc(user.uid).delete();
      print('Firestore document deleted');

      // 2. Delete from Firebase Auth
      await user.delete();
      print('Firebase Auth user deleted');

    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during account deletion: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error deleting account: $e');
      rethrow;
    }
  }

  // ================= PASSWORD RESET =================
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      print('Sending password reset email to: $email');

      await _auth.sendPasswordResetEmail(email: email.trim());

      print('Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during password reset: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error sending password reset: $e');
      rethrow;
    }
  }

  // ================= UPDATE EMAIL =================
  Future<void> updateEmail(String newEmail) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }

      print('Updating email from ${user.email} to $newEmail');

      // 1. Update in Firebase Auth
      await user.verifyBeforeUpdateEmail(newEmail.trim());

      // 2. Update in Firestore
      await updateCurrentUserData({
        'email': newEmail.trim(),
      });

      print('Email update process initiated');
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during email update: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error updating email: $e');
      rethrow;
    }
  }

  // ================= UPDATE PASSWORD =================
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }

      print('Updating password for user: ${user.email}');

      await user.updatePassword(newPassword);

      print('Password updated successfully');
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during password update: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error updating password: $e');
      rethrow;
    }
  }

  // ================= REAUTHENTICATE USER =================
  Future<void> reauthenticateUser(String password) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }

      print('Reauthenticating user: ${user.email}');

      // Get current email (could be different if user changed it)
      final email = user.email;
      if (email == null) {
        throw Exception('User email is null');
      }

      // Reauthenticate
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);

      print('Reauthentication successful');
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during reauthentication: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error during reauthentication: $e');
      rethrow;
    }
  }

  // ================= CHECK USER ROLE =================
  Future<String?> getUserRole(String uid) async {
    try {
      final userData = await getUserData(uid);
      return userData?['role'] as String?;
    } catch (e) {
      print('Error getting user role: $e');
      return null;
    }
  }

  // ================= CHECK IF CURRENT USER IS LECTURER =================
  Future<bool> isCurrentUserLecturer() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final role = await getUserRole(user.uid);
      return role == 'Lecturer';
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

      final role = await getUserRole(user.uid);
      return role == 'Student';
    } catch (e) {
      print('Error checking if user is student: $e');
      return false;
    }
  }

  // ================= LISTEN TO USER DOCUMENT CHANGES =================
  Stream<DocumentSnapshot> getUserDocumentStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // ================= LISTEN TO CURRENT USER DOCUMENT CHANGES =================
  Stream<DocumentSnapshot>? getCurrentUserDocumentStream() {
    final user = _auth.currentUser;
    if (user == null) return null;

    return getUserDocumentStream(user.uid);
  }

  // ================= GET ALL USERS (ADMIN FUNCTION) =================
  Future<List<Map<String, dynamic>>> getAllUsers({String? role}) async {
    try {
      Query query = _firestore.collection('users');

      // Filter by role if specified
      if (role != null) {
        query = query.where('role', isEqualTo: role);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // ================= GET USER BY EMAIL =================
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  // ================= VERIFY CURRENT USER =================
  Future<bool> verifyCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Refresh the user token
      await user.reload();
      return _auth.currentUser != null;
    } catch (e) {
      print('Error verifying current user: $e');
      return false;
    }
  }

  // ================= CHECK IF EMAIL IS VERIFIED =================
  bool isEmailVerified() {
    return _auth.currentUser?.emailVerified ?? false;
  }

  // ================= SEND EMAIL VERIFICATION =================
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }

      await user.sendEmailVerification();
      print('Email verification sent');
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException sending email verification: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Unexpected error sending email verification: $e');
      rethrow;
    }
  }
}