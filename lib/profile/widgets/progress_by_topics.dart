// profile/widgets/progress_by_topics.dart
import 'package:flutter/material.dart';

class ProgressByTopics extends StatelessWidget {
  final List<Map<String, dynamic>> topicProgress;

  const ProgressByTopics({
    super.key,
    required this.topicProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progress by Topics',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        topicProgress.isEmpty
            ? Center(
          child: Column(
            children: [
              Icon(Icons.bar_chart_outlined, size: 50, color: Colors.grey[400]), // Reduced size
              const SizedBox(height: 8),
              const Text(
                'No progress data yet',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                'Take quizzes to track your progress',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        )
            : Column(
          children: topicProgress.map((topic) {
            return TopicProgressRow(
              subject: topic['subject'] ?? 'Unknown',
              progress: topic['progress'] ?? 0.0,
              averageScore: topic['averageScore'] ?? 0,
              quizzesCount: topic['quizzesCount'] ?? 0,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class TopicProgressRow extends StatelessWidget {
  final String subject;
  final double progress;
  final int averageScore;
  final int quizzesCount;

  const TopicProgressRow({
    super.key,
    required this.subject,
    required this.progress,
    required this.averageScore,
    required this.quizzesCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10), // Reduced margin
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14, // Reduced font size
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$quizzesCount ${quizzesCount == 1 ? 'quiz' : 'quizzes'} • $averageScore% avg',
                  style: TextStyle(
                    fontSize: 11, // Reduced font size
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$averageScore%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16, // Reduced font size
                  color: _getScoreColor(averageScore),
                ),
              ),
              const SizedBox(height: 4), // Reduced spacing
              SizedBox(
                width: 80, // Reduced width
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6, // Reduced height
                  backgroundColor: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                  valueColor: AlwaysStoppedAnimation(
                    _getScoreColor(averageScore),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}