import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../learning_materials/models.dart'; // AppUser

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
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = userCredential.user!.uid;

    // Create user document in Firestore
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'role': role.trim(),
      'profileComplete': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return AppUser(
      uid: uid,
      fullName: fullName,
      email: email,
      role: role,
      profileComplete: false,
    );
  }

  // ================= LOGIN =================
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = userCredential.user!.uid;
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) throw Exception('User not found');

    final data = doc.data()!;
    return AppUser.fromMap(data);
  }

  // ================= LOGOUT =================
  Future<void> signOut() async => _auth.signOut();

  // ================= GET CURRENT USER =================
  Future<AppUser?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return AppUser.fromMap(data);
  }

  // ================= UPDATE USER =================
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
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
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ================= UPDATE EMAIL =================
  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.verifyBeforeUpdateEmail(newEmail.trim());
      // Update email in Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'email': newEmail.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ================= UPDATE PASSWORD =================
  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    }
  }

  // ================= DELETE ACCOUNT =================
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      // Delete user document from Firestore first
      await _firestore.collection('users').doc(user.uid).delete();
      // Then delete the auth account
      await user.delete();
    }
  }

  // ================= REAUTHENTICATE =================
  Future<void> reauthenticate(String email, String password) async {
    final user = _auth.currentUser;
    if (user != null) {
      final credential = fb.EmailAuthProvider.credential(
        email: email.trim(),
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    }
  }

  // ================= GET USER BY ID =================
  Future<AppUser?> getUserById(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!);
  }

  // ================= CHECK IF USER EXISTS =================
  Future<bool> userExists(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists;
  }

  // ================= LISTEN TO USER CHANGES =================
  Stream<AppUser?> streamUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data()!);
    });
  }
}