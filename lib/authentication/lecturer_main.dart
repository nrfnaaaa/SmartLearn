import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/learning_materials/material_upload_page.dart';
import '../learning_materials/models.dart';
import 'auth_service.dart';
import 'package:se_lab_project/HomeScreen/lecturer_dashboard.dart';
import 'package:se_lab_project/services/material_service.dart';

class LecturerMain extends StatefulWidget {
  final AppUser initialUser;

  const LecturerMain({super.key, required this.initialUser});

  @override
  State<LecturerMain> createState() => _LecturerMainState();
}

class _LecturerMainState extends State<LecturerMain> {
  late AppUser _user; // Now mutable in state
  final AuthService _authService = AuthService();
  final MaterialService _materialService = MaterialService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _initializeSampleMaterials();
  }

  Future<void> _initializeSampleMaterials() async {
    try {
      // Check if user already has materials
      final snapshot = await _firestore
          .collection('learning_materials')
          .where('uploadedById', isEqualTo: _user.uid)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        print('No materials found, adding sample materials...');

        final sampleMaterials = [
          LearningMaterial(
            id: '',
            title: 'Calculus Fundamentals: Limits and Derivatives',
            category: 'Mathematics',
            type: 'PDF',
            size: '4.2 MB',
            chapters: 8,
            uploadDate: Timestamp.now(),
            downloads: 157,
            uploadedBy: _user.fullName,
            uploadedById: _user.uid,
          ),
          LearningMaterial(
            id: '',
            title: 'Introduction to Python Programming',
            category: 'Computer Science',
            type: 'PDF',
            size: '5.7 MB',
            chapters: 12,
            uploadDate: Timestamp.now(),
            downloads: 234,
            uploadedBy: _user.fullName,
            uploadedById: _user.uid,
          ),
          LearningMaterial(
            id: '',
            title: 'Quantum Mechanics: Wave-Particle Duality',
            category: 'Physics',
            type: 'PDF',
            size: '3.1 MB',
            chapters: 6,
            uploadDate: Timestamp.now(),
            downloads: 89,
            uploadedBy: _user.fullName,
            uploadedById: _user.uid,
          ),
        ];

        for (var material in sampleMaterials) {
          await _materialService.addMaterial(material);
        }

        print('Sample materials added successfully');
      } else {
        print('User already has materials, skipping sample data');
      }
    } catch (e) {
      print('Error initializing sample materials: $e');
    }
  }

  void _handleNavigate(String route, BuildContext context) {
    switch (route) {
      case 'learning-materials':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaterialUploadPage(
              user: _user, // Pass the user
              onBack: () => Navigator.pop(context),
              onLogout: _handleLogout,
            ),
          ),
        );
        break;
      case 'question-bank':
        _showComingSoonSnackbar('Question Bank');
        break;
      case 'student-monitoring':
        _showComingSoonSnackbar('Student Monitoring');
        break;
      case 'notifications':
        _showComingSoonSnackbar('Notifications');
        break;
      case 'profile':
        _showComingSoonSnackbar('Profile');
        break;
      default:
        print('Navigating to: $route');
    }
  }

  void _showComingSoonSnackbar(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Coming Soon!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleLogout() async {
    try {
      await _authService.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      print('Error during logout: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error logging out: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LecturerDashboard(
      user: _user,
      onNavigate: (route) => _handleNavigate(route, context),
      onLogout: _handleLogout,
    );
  }
}