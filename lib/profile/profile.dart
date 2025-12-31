import 'package:flutter/material.dart';
import 'widgets/profile_header.dart';
import 'widgets/achievements_section.dart';
import 'widgets/badges_section.dart';
import 'widgets/learning_statistics.dart';
import 'widgets/progress_by_topics.dart';
import 'settings/settings_screen.dart';
import 'widgets/logout_button.dart';

class ProfileScreen extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String userRole;
  final int userLevel;
  final int userPoints;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    this.userLevel = 12,
    this.userPoints = 2450,
  });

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
                  builder: (context) => const SettingsScreen(),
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
              userName: userName,
              userEmail: userEmail,
              userRole: userRole,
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
            const LogoutButton(),
          ],
        ),
      ),
    );
  }
}