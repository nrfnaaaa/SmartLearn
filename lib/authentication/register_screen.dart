import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../authentication/auth_service.dart';
import '../learning_materials/models.dart';
import '../authentication/lecturer_main.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedRole = 'Student';
  bool _isLoading = false;
  String _error = '';
  String? _userId; // For saving FCM token

  String get _fullEmail =>
      _selectedRole.toLowerCase() == 'student'
          ? '${_usernameController.text.trim()}@siswa.unimas.my'
          : '${_usernameController.text.trim()}@unimas.my';

  // ================= REGISTER =================
  Future<void> _register() async {
    if (_fullNameController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your full name');
      return;
    }
    if (_usernameController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your username');
      return;
    }
    if (_passwordController.text.trim().length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      // Call AuthService.register
      final appUser = await _authService.register(
        email: _fullEmail,
        password: _passwordController.text.trim(),
        fullName: _fullNameController.text.trim(),
        role: _selectedRole.toLowerCase(),
      );

      _userId = appUser.uid;

      // Save FCM token if student
      if (appUser.isStudent) {
        await _saveFcmToken(appUser.uid);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Registration successful as ${appUser.role}!"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Navigate based on role
      if (appUser.isLecturer) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LecturerMain(initialUser: appUser)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(onLoginSuccess: (email, password) {}),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Registration failed: ${e.toString()}';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ================= SAVE FCM TOKEN =================
  Future<void> _saveFcmToken(String userId) async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'fcmToken': fcmToken,
        });
        print('FCM token saved: $fcmToken');
      }
    } catch (e) {
      print('Error saving FCM token: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    Color studentColor = const Color(0xFF4B3BFF);
    Color lecturerColor = const Color(0xFF9C8AF1);

    return Scaffold(
      backgroundColor: const Color(0xFFE6E0F8),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Logo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    Image.asset('assets/images/brainybytes.png', height: 140),
                    const SizedBox(height: 8),
                    const Text(
                      "SmartLearn",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4B3BFF),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text("Create Your Account",
                        style: TextStyle(fontSize: 16, color: Colors.black54)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Form container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Join SmartLearn",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // Role selection
                    Row(
                      children: [
                        _roleButton("Student", studentColor, 'assets/images/student.png'),
                        const SizedBox(width: 16),
                        _roleButton("Lecturer", lecturerColor, 'assets/images/lecturer.png'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Full Name
                    TextField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Color(0xFFF5F5F5),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Username
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: "Username",
                              prefixIcon: Icon(Icons.email),
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Color(0xFFF5F5F5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedRole == 'Student' ? '@siswa.unimas.my' : '@unimas.my',
                          style: const TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Password
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Color(0xFFF5F5F5),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Error message
                    if (_error.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error,
                                style: const TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),

                    // Sign Up Button
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _register,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: _selectedRole == 'Student'
                                ? const LinearGradient(
                                colors: [Color(0xFF4B3BFF), Color(0xFF9C8AF1)])
                                : const LinearGradient(
                                colors: [Color(0xFF9C8AF1), Color(0xFFFF6EC7)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: _isLoading
                                ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.person_add, color: Colors.white),
                                const SizedBox(width: 8),
                                Text(
                                  "Sign Up as $_selectedRole",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Already have an account
                    Center(
                      child: TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => LoginScreen(
                                    onLoginSuccess: (email, password) {})),
                          );
                        },
                        child: const Text(
                          "Already have an account? Sign In",
                          style: TextStyle(color: Color(0xFF4B3BFF)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Role button =================
  Widget _roleButton(String role, Color color, String iconPath) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
            _usernameController.clear();
            _error = '';
          });
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: isSelected
                ? role == 'Student'
                ? const LinearGradient(
                colors: [Color(0xFF4B3BFF), Color(0xFF9C8AF1)])
                : const LinearGradient(
                colors: [Color(0xFF9C8AF1), Color(0xFFFF6EC7)])
                : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(iconPath, height: 28, color: isSelected ? Colors.white : Colors.black),
              const SizedBox(width: 8),
              Text(
                role,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
