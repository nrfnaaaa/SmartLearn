import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'screens/analytics_screen.dart';
import '../firebase_options.dart'; // Added this

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with platform options for Windows/Android/iOS
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Firebase initialization skipped or failed: $e");
    // We continue so you can still see the UI with Mock Data
  }

  runApp(const AnalyticsTestApp());
}

class AnalyticsTestApp extends StatelessWidget {
  const AnalyticsTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Analytics Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AnalyticsScreen(),
    );
  }
}
