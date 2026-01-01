import 'package:flutter/material.dart';
import 'package:se_lab_project/learning_materials/material_upload_page.dart';
import '../learning_materials/models.dart'; // AppUser & LearningMaterial
import 'auth_service.dart';
import 'package:se_lab_project/HomeScreen/lecturer_dashboard.dart';

class LecturerMain extends StatefulWidget {
  final AppUser user;

  const LecturerMain({super.key, required this.user});

  @override
  State<LecturerMain> createState() => _LecturerMainState();
}

class _LecturerMainState extends State<LecturerMain> {
  late List<LearningMaterial> _materials;
  final AuthService _authService = AuthService();
  int _questionsCount = 120;
  int _studentsCount = 45;

  @override
  void initState() {
    super.initState();

    // Initialize sample materials
    _materials = [
      LearningMaterial(
        id: '1',
        title: 'Calculus Fundamentals',
        category: 'Mathematics',
        type: 'PDF',
        size: '2.4 MB',
        chapters: 8,
        uploadDate: '2024-01-15',
        downloads: 45,
        uploadedBy: widget.user.fullName,
      ),
      LearningMaterial(
        id: '2',
        title: 'Introduction to Programming',
        category: 'Computer Science',
        type: 'PDF',
        size: '3.2 MB',
        chapters: 12,
        uploadDate: '2024-01-10',
        downloads: 62,
        uploadedBy: widget.user.fullName,
      ),
      LearningMaterial(
        id: '3',
        title: 'Physics Basics',
        category: 'Physics',
        type: 'PDF',
        size: '1.8 MB',
        chapters: 6,
        uploadDate: '2024-01-05',
        downloads: 38,
        uploadedBy: widget.user.fullName,
      ),
    ];
  }

  // Handle navigation from dashboard
  void _handleNavigate(String route, BuildContext context) {
    switch (route) {
      case 'learning-materials':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaterialUploadPage(
              materials: _materials,
              onUpload: (newMaterial) {
                setState(() => _materials.add(newMaterial));
                Navigator.pop(context);
              },
              onDelete: (materialId) {
                setState(() => _materials.removeWhere((m) => m.id == materialId));
              },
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
    await _authService.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return LecturerDashboard(
      user: widget.user,
      materialsCount: _materials.length,
      questionsCount: _questionsCount,
      studentsCount: _studentsCount,
      onNavigate: (route) => _handleNavigate(route, context),
      onLogout: _handleLogout,
    );
  }
}