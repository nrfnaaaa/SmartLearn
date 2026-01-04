//ai_explanation_screen.dart

import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_screen.dart';

class AIExplanationScreen extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> recommendation;

  const AIExplanationScreen({
    super.key,
    required this.userId,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    final String subject = recommendation['subject'];
    final String difficulty = recommendation['difficulty'];
    final double avgScore =
    (recommendation['averageScore'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: const Text('AI Recommendation'),
        backgroundColor: const Color(0xFFB14DFF),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🤖 AI EXPLANATION CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB14DFF), Color(0xFFFF4D8D)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome,
                      color: Colors.white, size: 36),
                  const SizedBox(height: 12),
                  const Text(
                    'Why this recommendation?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Based on your previous quiz attempts, '
                        'your average score for $subject is '
                        '${avgScore.toStringAsFixed(1)}%. '
                        'This indicates that you may benefit from '
                        'additional practice at $difficulty difficulty.',
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            /// 📊 SUMMARY INFO
            _infoTile(
              icon: Icons.subject,
              title: 'Recommended Subject',
              value: subject,
            ),
            _infoTile(
              icon: Icons.trending_down,
              title: 'Suggested Difficulty',
              value: difficulty,
            ),
            _infoTile(
              icon: Icons.percent,
              title: 'Your Average Score',
              value: '${avgScore.toStringAsFixed(1)}%',
            ),

            const Spacer(),

            /// ▶️ START QUIZ BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  'Start Recommended Quiz',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B6CFF),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  final firestoreService = FirestoreService();

                  final questions =
                  await firestoreService.getQuestions(
                    subject,
                    difficulty,
                  );

                  if (questions.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                        Text('No questions found for this quiz'),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizQuestionScreen(
                        questions: questions,
                        subject: subject,
                        difficulty: difficulty,
                        userId: userId,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            /// 📊 VIEW PAST RESULTS (OPTIONAL)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.history),
                label: const Text('View Past Results'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  side:
                  const BorderSide(color: Colors.deepPurple),
                  padding:
                  const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Past results screen can be added later',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 INFO TILE
  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
