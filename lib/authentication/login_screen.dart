import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'register_screen.dart';
import 'package:se_lab_project/HomeScreen/home_screen_student.dart';
import '../authentication/lecturer_main.dart';
import '../learning_materials/models.dart';

class LoginScreen extends StatefulWidget {
  // Make the onLoginSuccess parameter optional by adding '?'
  final Function(String, String)? onLoginSuccess;

  // Update constructor to make parameter optional
  const LoginScreen({Key? key, this.onLoginSuccess}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String _error = '';
  String _selectedRole = 'student';

  String get _fullEmail =>
      _selectedRole == 'student'
          ? '${_usernameController.text.trim()}@siswa.unimas.my'
          : '${_usernameController.text.trim()}@unimas.my';

  Future<void> _login() async {
    if (_usernameController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      _showErrorPopup('Please enter username and password');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final appUser = await _authService.login(
        email: _fullEmail,
        password: _passwordController.text.trim(),
      );

      // Navigate based on user role
      if (appUser.isLecturer) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LecturerMain(initialUser: appUser)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreenStudent(user: appUser)),
        );
      }

      // Only call callback if it's provided
      if (widget.onLoginSuccess != null) {
        widget.onLoginSuccess!(_fullEmail, _passwordController.text.trim());
      }
    } catch (e) {
      String errorMessage = 'Login failed.';
      if (e.toString().contains('wrong-password'))
        errorMessage = 'Incorrect password.';
      if (e.toString().contains('user-not-found'))
        errorMessage = 'No account found for this username.';
      _showErrorPopup(errorMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorPopup(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top gradient header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: _selectedRole == 'student'
                        ? const LinearGradient(
                      colors: [Color(0xFF4B3BFF), Color(0xFF9C8AF1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : const LinearGradient(
                      colors: [Color(0xFF9C8AF1), Color(0xFFFF6EC7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/brainybytes.png',
                        height: 30,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "SmartLearn",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Error icon
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 32,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Title
                      Text(
                        "Login Failed",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _selectedRole == 'student'
                              ? const Color(0xFF4B3BFF)
                              : const Color(0xFFFF6EC7),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Message
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: _selectedRole == 'student'
                                ? const Color(0xFF4B3BFF)
                                : const Color(0xFFFF6EC7),
                          ),
                          child: const Text(
                            "Try Again",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Help text
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: Text(
                          "Don't have an account? Sign Up",
                          style: TextStyle(
                            color: _selectedRole == 'student'
                                ? const Color(0xFF4B3BFF)
                                : const Color(0xFFFF6EC7),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final boxWidth = (screenWidth - 64) / 3;

    return Scaffold(
      backgroundColor: const Color(0xFFE6E0F8),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top logo and features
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
                    const Text("by BrainyBytes",
                        style: TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 4),
                    const Text(
                      "Adaptive AI for Personalized Learning",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    // Feature boxes row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _featureBox(
                            "Adaptive AI", 'assets/images/brain.png', boxWidth),
                        const SizedBox(width: 12),
                        _featureBox("Smart Quizzes", 'assets/images/quiz.png',
                            boxWidth),
                        const SizedBox(width: 12),
                        _featureBox("Track Progress", 'assets/images/book.png',
                            boxWidth),
                      ],
                    ),
                  ],
                ),
              ),
              // Login form container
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
                    const Text("Welcome Back",
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _roleButton("student", 'assets/images/student.png'),
                        const SizedBox(width: 16),
                        _roleButton("lecturer", 'assets/images/lecturer.png'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: "Username",
                        suffixText: _selectedRole == 'student'
                            ? '@siswa.unimas.my'
                            : '@unimas.my',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: "Password"),
                      onSubmitted: (_) => _login(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              const EdgeInsets.symmetric(vertical: 16)),
                          shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          backgroundColor:
                          MaterialStateProperty.resolveWith((states) {
                            return null;
                          }),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: _selectedRole == 'student'
                                ? const LinearGradient(colors: [
                              Color(0xFF4B3BFF),
                              Color(0xFF9C8AF1)
                            ])
                                : const LinearGradient(colors: [
                              Color(0xFF9C8AF1),
                              Color(0xFFFF6EC7)
                            ]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            height: 50,
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : Text(
                              "Sign In as ${_selectedRole == 'student'
                                  ? 'Student'
                                  : 'Lecturer'}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(_error,
                            style: const TextStyle(color: Colors.red)),
                      ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          );
                        },
                        child: const Text(
                          "Don't have an account? Sign Up",
                          style: TextStyle(
                              color: Colors.blue, fontWeight: FontWeight.bold),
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
  Widget _featureBox(String title, String iconPath, double width) {
    return Container(
      width: width,
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(iconPath, height: 48, width: 48),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ================= Role selection button =================
  Widget _roleButton(String role, String iconPath) {
    final selected = _selectedRole == role;
    final displayText = role == 'student' ? 'Student' : 'Lecturer';

    Gradient? gradient;
    if (selected) {
      gradient = role == 'student'
          ? LinearGradient(
        colors: [
          Color(0xFF4B3BFF).withOpacity(0.7),
          Color(0xFF9C8AF1).withOpacity(0.7)
        ],
      )
          : LinearGradient(
        colors: [
          Color(0xFF9C8AF1).withOpacity(0.7),
          Color(0xFFFF6EC7).withOpacity(0.7)
        ],
      );
    }

    Color iconColor;
    if (selected && role == "student") {
      iconColor = Colors.black;
    } else if (selected && role == "lecturer") {
      iconColor = Colors.white;
    } else {
      iconColor = Colors.black;
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: selected ? null : Colors.white,
            gradient: gradient,
            borderRadius: BorderRadius.circular(12),
            border: selected ? null : Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconPath,
                height: 28,
                color: iconColor,
              ),
              const SizedBox(height: 4),
              Text(
                displayText,
                style: TextStyle(
                  color:
                  selected && role == "lecturer" ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}