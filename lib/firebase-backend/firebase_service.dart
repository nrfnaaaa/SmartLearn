import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // CREATE / UPDATE
  Future<void> storeData(
      String collection, String docId, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(docId).set(data);
  }

  // READ
  Future<DocumentSnapshot> retrieveData(
      String collection, String docId) async {
    return await _db.collection(collection).doc(docId).get();
  }

  // DELETE
  Future<void> deleteData(String collection, String docId) async {
    await _db.collection(collection).doc(docId).delete();
  }
}
