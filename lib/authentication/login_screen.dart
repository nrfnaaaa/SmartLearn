import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'register_screen.dart';
import 'package:se_lab_project/HomeScreen/home_screen_student.dart';
import 'lecturer_main.dart'; // Changed from home_screen_lecturer.dart
import '../learning_materials/models.dart';

class LoginScreen extends StatefulWidget {
  final Function(String, String) onLoginSuccess;

  const LoginScreen({Key? key, required this.onLoginSuccess}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String _error = '';
  String _selectedRole = 'Student';

  String get _fullEmail {
    if (_selectedRole == 'Student') {
      return '${_usernameController.text.trim()}@siswa.unimas.my';
    } else {
      return '${_usernameController.text.trim()}@unimas.my';
    }
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final email = _fullEmail;
      final firebaseUser = await _authService.signInWithEmailAndPassword(
        email,
        _passwordController.text.trim(),
      );

      if (firebaseUser != null) {
        // SUCCESS! Now navigate to the appropriate dashboard
        if (_selectedRole == 'Lecturer') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LecturerMain(
                userEmail: email,
                username: _usernameController.text.trim().isEmpty
                    ? 'Lecturer'
                    : _usernameController.text.trim(),
              ),
            ),
          );
        } else {
          // STUDENT DASHBOARD
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreenStudent(
                userEmail: email,
              ),
            ),
          );
        }
      } else {
        setState(() {
          _error = 'Login failed. Please check your credentials.';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6E0F8),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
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
                    const Text("by BrainyBytes", style: TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 4),
                    const Text(
                      "Adaptive AI for Personalized Learning",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _featureBox("Adaptive AI", 'assets/images/brain.png'),
                        _featureBox("Smart Quizzes", 'assets/images/quiz.png'),
                        _featureBox("Track Progress", 'assets/images/book.png'),
                      ],
                    ),
                  ],
                ),
              ),

              // Form Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Welcome Back", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Text("I am a:", style: TextStyle(fontSize: 16, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _roleButton("Student", 'assets/images/student.png'),
                        const SizedBox(width: 16),
                        _roleButton("Lecturer", 'assets/images/lecturer.png'),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Email Field with fixed domain
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _usernameController,
                              decoration: InputDecoration(
                                labelText: "Username",
                                hintText: _selectedRole == 'Student' ? "student" : "lecturer",
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            color: Colors.grey[200],
                            child: Text(
                              _selectedRole == 'Student' ? '@siswa.unimas.my' : '@unimas.my',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Full email: $_fullEmail',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Password
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Password",
                        hintText: "Enter your password",
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        suffixIcon: SizedBox(
                          width: 80,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text("Forgot?", style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Sign In Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9C8AF1),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                          "Sign In as $_selectedRole",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Sign Up link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? "),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(color: Color(0xFF4B3BFF), fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),

                    if (_error.isNotEmpty)
                      Center(
                        child: Text(_error, style: const TextStyle(color: Colors.red)),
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

  Widget _featureBox(String title, String iconPath) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(iconPath, height: 32),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B3BFF), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _roleButton(String role, String iconPath) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
            _usernameController.text = '';
          });
        },
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF9C8AF1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF9C8AF1)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(iconPath, height: 28),
              const SizedBox(height: 4),
              Text(
                role,
                style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF9C8AF1), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}