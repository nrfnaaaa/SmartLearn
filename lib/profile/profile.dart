import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'widgets/profile_header.dart';
import 'widgets/achievements_section.dart';
import 'widgets/badges_section.dart';
import 'widgets/learning_statistics.dart';
import 'widgets/progress_by_topics.dart';
import 'settings/settings_screen.dart';
import 'widgets/logout_button.dart';
import '../learning_materials/models.dart';

class ProfileScreen extends StatelessWidget {
  final AppUser user;
  final int userLevel;
  final int userPoints;

  const ProfileScreen({
    super.key,
    required this.user,
    this.userLevel = 12,
    this.userPoints = 2450,
  });

  void _handleLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await FirebaseAuth.instance.signOut();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to login screen or home
        Navigator.popUntil(context, (route) => route.isFirst);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    currentUser: user,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(
              userName: user.fullName,
              userEmail: user.email,
              userRole: user.role,
              userLevel: userLevel,
              userPoints: userPoints,
              pointsToNextLevel: 50,
            ),
            const SizedBox(height: 32),
            const AchievementsSection(),
            const SizedBox(height: 32),
            const BadgesSection(),
            const SizedBox(height: 32),
            LearningStatistics(
              studyTime: const Duration(hours: 24, minutes: 35),
              averageScore: 85,
              bestStreak: 7,
              topicsMastered: 2,
            ),
            const SizedBox(height: 32),
            const ProgressByTopics(),
            const SizedBox(height: 40),
            // Option 1: Use your existing LogoutButton (if it doesn't need parameters)
            const LogoutButton(),

            // OR Option 2: Create a custom logout button here
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton.icon(
            //     icon: const Icon(Icons.logout),
            //     label: const Text('Logout'),
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.red,
            //       padding: const EdgeInsets.symmetric(vertical: 16),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(12),
            //       ),
            //     ),
            //     onPressed: () => _handleLogout(context),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}