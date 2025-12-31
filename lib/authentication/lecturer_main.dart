import 'package:flutter/material.dart';
import 'package:se_lab_project/HomeScreen/lecturer_dashboard.dart';
import 'package:se_lab_project/learning_materials/material_upload_page.dart';
import '../learning_materials/models.dart';
import 'auth_service.dart';

class LecturerMain extends StatefulWidget {
  final String userEmail;
  final String username;

  const LecturerMain({
    super.key,
    required this.userEmail,
    required this.username,
  });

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
    // Initialize materials in initState where we can access widget.username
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
        uploadedBy: widget.username,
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
        uploadedBy: widget.username,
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
        uploadedBy: widget.username,
      ),
    ];
  }

  void _handleNavigate(String route, BuildContext context) {
    switch (route) {
      case 'learning-materials':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MaterialUploadPage(
              materials: _materials,
              onUpload: (newMaterial) {
                setState(() {
                  _materials.add(newMaterial);
                });
                Navigator.pop(context);
              },
              onDelete: (materialId) {
                setState(() {
                  _materials.removeWhere((m) => m.id == materialId);
                });
              },
              onBack: () => Navigator.pop(context),
              onLogout: _handleLogout,
            ),
          ),
        );
        break;
      case 'question-bank':
      // Navigate to question bank page
        _showComingSoonSnackbar('Question Bank');
        break;
      case 'student-monitoring':
      // Navigate to student monitoring page
        _showComingSoonSnackbar('Student Monitoring');
        break;
      case 'profile':
      // Navigate to profile page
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
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleLogout() {
    _authService.signOut();
    // Navigate back to login screen
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return LecturerDashboard(
      user: User(
        name: widget.username,
        email: widget.userEmail,
        role: 'Lecturer',
      ),
      materialsCount: _materials.length,
      questionsCount: _questionsCount,
      studentsCount: _studentsCount,
      onNavigate: (route) => _handleNavigate(route, context),
      onLogout: _handleLogout,
    );
  }
}