import 'package:flutter/material.dart';
import 'package:se_lab_project/authentication/login_screen.dart';
import 'learning_materials_page.dart';
import 'material_upload_page.dart';
import 'lecturer_dashboard.dart';
import 'models.dart';
import 'package:se_lab_project/authentication/auth_service.dart';

void main() {
  runApp(SmartLearnApp());
}

class SmartLearnApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartLearn',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      home: AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _auth = AuthService();
  User? _currentUser;
  String _userRole = 'Student'; // Default role

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
  }

  void _checkCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      // For demo: determine role from email
      // In real app, you would store role in Firestore
      final email = user.email ?? '';
      final role = email.contains('lecturer') || email.contains('@unimas.my')
          ? 'Lecturer'
          : 'Student';

      setState(() {
        _currentUser = User(
          name: user.displayName ?? email.split('@').first,
          email: email,
          role: role,
        );
        _userRole = role;
      });
    }
  }

  void _handleLogin(String role, String email) {
    // Determine role based on email or selection
    final userRole = email.contains('lecturer') || email.contains('@unimas.my')
        ? 'Lecturer'
        : role;

    setState(() {
      _currentUser = User(
        name: email.split('@').first,
        email: email,
        role: userRole,
      );
      _userRole = userRole;
    });
  }

  void _handleLogout() async {
    await _auth.signOut();
    setState(() {
      _currentUser = null;
      _userRole = 'Student';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return LoginScreen(
        onLoginSuccess: _handleLogin,
      );
    }

    return AppHomePage(
      user: _currentUser!,
      userRole: _userRole,
      onLogout: _handleLogout,
    );
  }
}

class AppHomePage extends StatefulWidget {
  final User user;
  final String userRole;
  final VoidCallback onLogout;

  AppHomePage({
    required this.user,
    required this.userRole,
    required this.onLogout,
  });

  @override
  _AppHomePageState createState() => _AppHomePageState();
}

class _AppHomePageState extends State<AppHomePage> {
  String _currentPage = 'dashboard'; // Default for lecturer
  List<LearningMaterial> _materials = [
    LearningMaterial(
      id: '1',
      title: 'Calculus Fundamentals',
      category: 'Mathematics',
      type: 'PDF',
      size: '2.4 MB',
      chapters: 8,
      uploadDate: '2024-01-15',
      downloads: 234,
      uploadedBy: 'Dr. Sarah Wong',
    ),
    LearningMaterial(
      id: '2',
      title: 'Introduction to Programming',
      category: 'Computer Science',
      type: 'PDF',
      size: '3.1 MB',
      chapters: 12,
      uploadDate: '2024-01-10',
      downloads: 189,
      uploadedBy: 'Dr. Sarah Wong',
    ),
    LearningMaterial(
      id: '3',
      title: 'Quantum Mechanics Basics',
      category: 'Physics',
      type: 'PDF',
      size: '4.2 MB',
      chapters: 6,
      uploadDate: '2024-01-05',
      downloads: 156,
      uploadedBy: 'Dr. Sarah Wong',
    ),
    LearningMaterial(
      id: '4',
      title: 'Organic Chemistry Basics',
      category: 'Chemistry',
      type: 'PDF',
      size: '3.8 MB',
      chapters: 10,
      uploadDate: '2024-01-12',
      downloads: 178,
      uploadedBy: 'Dr. Sarah Wong',
    ),
    LearningMaterial(
      id: '5',
      title: 'Cell Biology',
      category: 'Biology',
      type: 'PDF',
      size: '2.9 MB',
      chapters: 7,
      uploadDate: '2024-01-08',
      downloads: 145,
      uploadedBy: 'Dr. Sarah Wong',
    ),
    LearningMaterial(
      id: '6',
      title: 'English Literature',
      category: 'English',
      type: 'PDF',
      size: '3.5 MB',
      chapters: 9,
      uploadDate: '2024-01-03',
      downloads: 198,
      uploadedBy: 'Dr. Sarah Wong',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Set initial page based on user role
    _currentPage = widget.userRole == 'Lecturer' ? 'dashboard' : 'learning-materials';
  }

  void _navigateTo(String page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _handleUpload(LearningMaterial material) {
    setState(() {
      _materials = [..._materials, material];
    });
  }

  void _handleDelete(String id) {
    setState(() {
      _materials.removeWhere((material) => material.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentPage) {
      case 'dashboard':
        return LecturerDashboard(
          user: widget.user,
          materialsCount: _materials.length,
          questionsCount: 156,
          studentsCount: 45,
          onNavigate: _navigateTo,
          onViewLearningMaterials: () => _navigateTo('learning-materials'),
          onLogout: widget.onLogout,
        );
      case 'learning-materials':
        return LearningMaterialsPage(
          materials: _materials,
          user: widget.user,
          onBack: widget.userRole == 'Lecturer'
              ? () => _navigateTo('dashboard')
              : null,
          onLogout: widget.onLogout,
        );
      case 'material-upload':
        return MaterialUploadPage(
          materials: _materials,
          onUpload: _handleUpload,
          onDelete: _handleDelete,
          onBack: () => _navigateTo('dashboard'),
          onLogout: widget.onLogout,
        );
      default:
        return Scaffold(
          body: Center(
            child: Text('Page not found'),
          ),
        );
    }
  }
}