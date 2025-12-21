import 'package:flutter/material.dart';
import 'profile.dart';

void main() {
  runApp(const ProfileTestApp());
}

class ProfileTestApp extends StatelessWidget {
  const ProfileTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProfileScreen(),
    );
  }
}
