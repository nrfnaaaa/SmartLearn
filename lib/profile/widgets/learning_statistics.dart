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

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'label': 'Total Study Time',
        'value': formatDuration(studyTime),
        'icon': Icons.schedule,
        'color': Colors.blue,
      },
      {
        'label': 'Average Score',
        'value': '$averageScore%',
        'icon': Icons.bar_chart,
        'color': Colors.purple,
      },
      {
        'label': 'Best Streak',
        'value': '$bestStreak days',
        'icon': Icons.local_fire_department,
        'color': Colors.green,
      },
      {
        'label': 'Topics Mastered',
        'value': '$topicsMastered',
        'icon': Icons.school,
        'color': Colors.orange,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Learning Statistics',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.8,
          children: stats.map((stat) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stat['color'] as Color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(stat['icon'] as IconData, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stat['label'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          stat['value'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
