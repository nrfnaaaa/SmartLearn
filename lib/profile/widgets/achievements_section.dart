import 'package:flutter/material.dart';

class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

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
          children: const [
            Expanded(
              child: AchievementBox(
                icon: Icons.emoji_events,
                title: 'Quizzes Completed',
                value: '47',
                color: Colors.blue,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: AchievementBox(
                icon: Icons.star,
                title: 'Total Points',
                value: '2450',
                color: Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Second Row
        Row(
          children: const [
            Expanded(
              child: AchievementBox(
                icon: Icons.flash_on,
                title: 'Current Level',
                value: '12',
                color: Colors.green,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: AchievementBox(
                icon: Icons.badge,
                title: 'Badges Earned',
                value: '4',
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
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
