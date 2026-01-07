// profile/widgets/achievements_section.dart
import 'package:flutter/material.dart';

class AchievementsSection extends StatelessWidget {
  final int quizzesCompleted;
  final int totalPoints;
  final int userLevel;
  final int badgesEarned;

  const AchievementsSection({
    super.key,
    required this.quizzesCompleted,
    required this.totalPoints,
    required this.userLevel,
    required this.badgesEarned,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Achievements',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // First Row
        Row(
          children: [
            Expanded(
              child: AchievementBox(
                icon: Icons.quiz_outlined,
                title: 'Quizzes Completed',
                value: '$quizzesCompleted',
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AchievementBox(
                icon: Icons.star_outline,
                title: 'Total Points',
                value: '$totalPoints',
                color: Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // Reduced spacing

        // Second Row
        Row(
          children: [
            Expanded(
              child: AchievementBox(
                icon: Icons.flash_on_outlined,
                title: 'Current Level',
                value: '$userLevel',
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AchievementBox(
                icon: Icons.badge_outlined,
                title: 'Badges Earned',
                value: '$badgesEarned',
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AchievementBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const AchievementBox({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90, // Reduced height
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 6, // Reduced blur
            offset: const Offset(0, 3), // Reduced offset
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 24), // Reduced icon size
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11, // Reduced font size
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16, // Reduced font size
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}