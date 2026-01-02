import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'authentication/login_screen.dart';
import 'HomeScreen/home_screen_student.dart';
import 'authentication/lecturer_main.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartLearn',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4B3BFF),
          primary: const Color(0xFF4B3BFF),
          secondary: const Color(0xFF9C8AF1),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4B3BFF),
          foregroundColor: Colors.white,
          elevation: 4,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4B3BFF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF4B3BFF), width: 2),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
      // Optional: If you want to handle navigation globally, you can use onGenerateRoute
      // onGenerateRoute: (settings) {
      //   switch (settings.name) {
      //     case '/':
      //       return MaterialPageRoute(builder: (_) => const LoginScreen());
      //     case '/student':
      //       final user = settings.arguments as AppUser;
      //       return MaterialPageRoute(builder: (_) => HomeScreenStudent(user: user));
      //     case '/lecturer':
      //       final user = settings.arguments as AppUser;
      //       return MaterialPageRoute(builder: (_) => LecturerMain(initialUser: user));
      //     default:
      //       return MaterialPageRoute(builder: (_) => const LoginScreen());
      //   }
      // },
    );
  }
}

// Optional: If you want a wrapper that handles auth state
// class AuthWrapper extends StatelessWidget {
//   const AuthWrapper({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // You can add Firebase auth listener here if needed
//     return const LoginScreen(
//       onLoginSuccess: (email, password) {
//         // This callback is now handled inside LoginScreen itself
//         // LoginScreen navigates to appropriate screen based on user role
//       },
//     );
//   }
// }