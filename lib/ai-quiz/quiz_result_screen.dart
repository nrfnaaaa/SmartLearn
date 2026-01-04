import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';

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
  State<QuizResultScreen> createState() =>
      _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  final FirestoreService _firestoreService =
  FirestoreService();

  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _saveResult();
  }

  Future<void> _saveResult() async {
    if (_saved) return;

    await _firestoreService.saveQuizResult(
      userId: widget.userId, // REAL USER
      subject: widget.subject,
      difficulty: widget.difficulty,
      score: widget.score,
      total: widget.total,
    );

    _saved = true;
  }

  @override
  Widget build(BuildContext context) {
    final percentage =
    ((widget.score / widget.total) * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      appBar: AppBar(
        title: Text(widget.quizTitle),
        backgroundColor: const Color(0xFF5B6CFF),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 80,
                color: Colors.amber,
              ),
              const SizedBox(height: 16),
              Text(
                'Your Score',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.score} / ${widget.total}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 20,
                  color: percentage >= 70
                      ? Colors.green
                      : Colors.red,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(
                      context, (route) => route.isFirst);
                },
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
