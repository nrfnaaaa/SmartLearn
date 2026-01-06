import 'package:flutter/material.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizTitle;
  final int score;
  final int total;
  final String subject;
  final String difficulty;
  final String userId;

  const QuizResultScreen({
    super.key,
    required this.quizTitle,
    required this.score,
    required this.total,
    required this.subject,
    required this.difficulty,
    required this.userId,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  @override
  Widget build(BuildContext context) {
    final percentage = ((widget.score / widget.total) * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: Text(widget.quizTitle),
        backgroundColor: const Color(0xFF5B6CFF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Result icon
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              child: Icon(
                percentage >= 90 ? Icons.emoji_events :
                percentage >= 75 ? Icons.star :
                percentage >= 60 ? Icons.sentiment_very_satisfied :
                Icons.sentiment_dissatisfied,
                size: 100,
                color: percentage >= 90 ? Colors.amber :
                percentage >= 75 ? Colors.green :
                percentage >= 60 ? Colors.orange : Colors.red,
              ),
            ),

            // Score display
            Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.only(bottom: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Quiz Completed!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${widget.score}/${widget.total}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: percentage >= 90 ? Colors.green :
                      percentage >= 75 ? Colors.green :
                      percentage >= 60 ? Colors.orange : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${widget.subject} • ${widget.difficulty}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),

                  // Performance feedback
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: percentage >= 75 ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: percentage >= 75 ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          percentage >= 75 ? Icons.arrow_upward : Icons.tips_and_updates,
                          color: percentage >= 75 ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            percentage >= 90 ? 'Outstanding performance! Perfect score!' :
                            percentage >= 75 ? 'Excellent work! You mastered this topic!' :
                            percentage >= 60 ? 'Good progress! Continue practicing to improve!' :
                            'Keep practicing! Review the material and try again!',
                            style: TextStyle(
                              color: percentage >= 75 ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Action buttons - PROFESSIONAL PHRASING
            Column(
              children: [
                // Option 1: Attempt Quiz Again (Professional phrasing)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.replay),
                    label: const Text('Attempt Quiz Again'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5B6CFF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: const BorderSide(color: Color(0xFF5B6CFF)),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // Go back to retry quiz
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Option 2: Return to Dashboard (Main action)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.dashboard),
                    label: const Text('Return to Dashboard'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5B6CFF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}