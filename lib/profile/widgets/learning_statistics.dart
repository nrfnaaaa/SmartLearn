// profile/widgets/learning_statistics.dart
import 'package:flutter/material.dart';

class LearningStatistics extends StatelessWidget {
  final Duration studyTime;
  final int averageScore;
  final int bestStreak;
  final int topicsMastered;

  const LearningStatistics({
    super.key,
    required this.studyTime,
    required this.averageScore,
    required this.bestStreak,
    required this.topicsMastered,
  });

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Learning Statistics',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Stats Grid with smaller cards
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3, // Made this smaller (was 1.5)
          children: [
            StatCard(
              icon: Icons.timer_outlined,
              title: 'Study Time',
              value: _formatDuration(studyTime),
              color: Colors.blue,
            ),
            StatCard(
              icon: Icons.percent_outlined,
              title: 'Average Score',
              value: '$averageScore%',
              color: averageScore >= 70 ? Colors.green :
              averageScore >= 50 ? Colors.orange : Colors.red,
            ),
            StatCard(
              icon: Icons.local_fire_department_outlined,
              title: 'Best Streak',
              value: '$bestStreak days',
              color: Colors.orange,
            ),
            StatCard(
              icon: Icons.school_outlined,
              title: 'Topics Mastered',
              value: '$topicsMastered',
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24), // Reduced icon size
          const SizedBox(height: 8), // Reduced spacing
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 12, // Reduced font size
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4), // Reduced spacing
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18, // Reduced font size
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}