import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/learning_materials/models.dart';

class MaterialService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new material to Firestore
  Future<void> addMaterial(LearningMaterial material) async {
    try {
      // Add to materials collection
      await _firestore.collection('learning_materials').add(material.toMap());

      print('Material added successfully: ${material.title}');
    } catch (e) {
      print('Error adding material: $e');
      throw Exception('Failed to upload material: $e');
    }
  }

  // Get all materials for a specific user
  Stream<List<LearningMaterial>> getUserMaterialsStream(String userId) {
    return _firestore
        .collection('learning_materials')
        .where('uploadedById', isEqualTo: userId)
        .orderBy('uploadDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
        .toList());
  }

  // Get materials count for a user (dynamically calculated)
  Stream<int> getUserMaterialsCountStream(String userId) {
    return _firestore
        .collection('learning_materials')
        .where('uploadedById', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Delete a material
  Future<void> deleteMaterial(String materialId) async {
    try {
      await _firestore.collection('learning_materials').doc(materialId).delete();
      print('Material deleted successfully: $materialId');
    } catch (e) {
      print('Error deleting material: $e');
      throw Exception('Failed to delete material: $e');
    }
  }

  // Increment download count
  Future<void> incrementDownloads(String materialId) async {
    try {
      await _firestore.collection('learning_materials').doc(materialId).update({
        'downloads': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing downloads: $e');
    }
  }

  // Get recent materials (for dashboard)
  Stream<List<LearningMaterial>> getRecentMaterials(String userId, {int limit = 5}) {
    return _firestore
        .collection('learning_materials')
        .where('uploadedById', isEqualTo: userId)
        .orderBy('uploadDate', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
        .toList());
  }

  // Search materials by title or category
  Stream<List<LearningMaterial>> searchMaterials(String userId, String query) {
    return _firestore
        .collection('learning_materials')
        .where('uploadedById', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
        .where((material) =>
    material.title.toLowerCase().contains(query.toLowerCase()) ||
        material.category.toLowerCase().contains(query.toLowerCase()))
        .toList());
  }
}