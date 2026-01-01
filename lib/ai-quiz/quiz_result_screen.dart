import 'package:flutter/material.dart';
import '../services/quiz_service.dart';
import '../services/quiz_storage_service.dart';

class QuizResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final String topic;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    final nextDifficulty = QuizService.adaptDifficulty(
      correctAnswers: score,
      totalQuestions: total,
    );

    QuizStorageService.saveQuizResult(
      topic: topic,
      score: score,
      total: total,
      nextDifficulty: nextDifficulty,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Quiz Result")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              "You scored $score / $total",
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "Recommended next difficulty: $nextDifficulty",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Back to Home"),
            )
          ],
        ),
      ),
    );
  }
}
