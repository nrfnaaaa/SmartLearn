import 'package:flutter/material.dart';

class ProgressByTopics extends StatelessWidget {
  const ProgressByTopics({super.key});

  @override
  Widget build(BuildContext context) {
    final topics = [
      {
        'name': 'Computer Science',
        'progress': 0.95,
        'status': 'Strong',
        'color': Colors.green,
      },
      {
        'name': 'Mathematics',
        'progress': 0.90,
        'status': 'Strong',
        'color': Colors.green,
      },
      {
        'name': 'Physics',
        'progress': 0.55,
        'status': 'Needs Practice',
        'color': Colors.orange,
      },
      {
        'name': 'Chemistry',
        'progress': 0.50,
        'status': 'Needs Practice',
        'color': Colors.orange,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progress by Topic',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...topics.map((topic) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic['name'] as String,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: topic['progress'] as double,
                    minHeight: 10,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(topic['color'] as Color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  topic['status'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: topic['color'] as Color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
