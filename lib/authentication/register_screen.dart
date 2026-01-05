import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import '../learning_materials/models.dart';
import '../authentication/lecturer_main.dart';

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

  bool _isLoading = false;
  String _error = '';
  String _selectedRole = 'Student';

  String get _fullEmail =>
      _selectedRole == 'Student'
          ? '${_usernameController.text.trim()}@siswa.unimas.my'
          : '${_usernameController.text.trim()}@unimas.my';

  Future<void> _register() async {
    // Validate inputs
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
      print('🚀 Starting registration process...');
      print('📧 Email: $_fullEmail');
      print('👤 Role: $_selectedRole');

      final appUser = await _authService.register(
        email: _fullEmail,
        password: _passwordController.text.trim(),
        fullName: _fullNameController.text.trim(),
        role: _selectedRole,
      );

      print('🎉 Registration successful!');
      print('✅ User ID: ${appUser.uid}');
      print('✅ User Role: ${appUser.role}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Registration successful as ${appUser.role}!"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Navigate based on role
      if (appUser.role.toLowerCase() == 'lecturer') {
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
      print('❌ Registration error caught: $e');
      print('📊 Full error details: ${e.toString()}');

      String errorMessage = 'Registration failed. Please try again.';

      // Firebase Auth errors
      if (e.toString().contains('email-already-in-use')) {
        errorMessage = 'This email is already registered. Please login instead.';
      } else if (e.toString().contains('weak-password')) {
        errorMessage = 'Password is too weak. Please use a stronger password.';
      } else if (e.toString().contains('network-request-failed')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Invalid email format. Please check your email.';
      } else if (e.toString().contains('operation-not-allowed')) {
        errorMessage = 'Email/password accounts are not enabled. Contact support.';
      }
      // Firestore errors
      else if (e.toString().contains('PERMISSION_DENIED')) {
        errorMessage = 'Firestore permission denied. Please check security rules.';
      } else if (e.toString().contains('not-found')) {
        errorMessage = 'User document not found. Please try again.';
      }

      setState(() => _error = errorMessage);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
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
              // Logo and feature boxes
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    Image.asset('assets/images/brainybytes.png', height: 140),
                    const SizedBox(height: 8),
                    const Text(
                      "SmartLearn",
                      style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF4B3BFF)),
                    ),
                    const SizedBox(height: 4),
                    const Text("Create Your Account", style: TextStyle(fontSize: 16, color: Colors.black54)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: _featureBox("Adaptive AI", 'assets/images/brain.png')),
                        const SizedBox(width: 12),
                        Expanded(child: _featureBox("Smart Quizzes", 'assets/images/quiz.png')),
                        const SizedBox(width: 12),
                        Expanded(child: _featureBox("Track Progress", 'assets/images/book.png')),
                      ],
                    ),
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

                    // Sign Up Button with gradient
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
                        onPressed: _isLoading ? null : () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => LoginScreen(onLoginSuccess: (email, password) {})),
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

  // ================= Feature box =================
  Widget _featureBox(String title, String iconPath) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(iconPath, height: 60, width: 60),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ================= Role button with icon =================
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
                ? const LinearGradient(colors: [Color(0xFF4B3BFF), Color(0xFF9C8AF1)])
                : const LinearGradient(colors: [Color(0xFF9C8AF1), Color(0xFFFF6EC7)])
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