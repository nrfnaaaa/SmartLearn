import 'package:flutter/material.dart';
import 'quiz_question_model.dart';
import 'quiz_result_screen.dart';

class QuizQuestionScreen extends StatefulWidget {
  final List<QuizQuestion> questions;
  final String subject;
  final String difficulty;
  final String userId;

  const QuizQuestionScreen({
    super.key,
    required this.questions,
    required this.subject,
    required this.difficulty,
    required this.userId,
  });

  @override
  State<QuizQuestionScreen> createState() =>
      _QuizQuestionScreenState();
}

class _QuizQuestionScreenState
    extends State<QuizQuestionScreen> {
  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;

  void _nextQuestion() {
    if (selectedAnswer ==
        widget.questions[currentIndex].correctAnswer) {
      score++;
    }

    if (currentIndex < widget.questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            quizTitle:
            '${widget.subject} (${widget.difficulty})',
            score: score,
            total: widget.questions.length,
            subject: widget.subject,
            difficulty: widget.difficulty,
            userId: widget.userId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question ${currentIndex + 1}',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              question.question,
              style: const TextStyle(fontSize: 18),
            ),
          ),
          ...List.generate(
            question.options.length,
                (index) => RadioListTile<int>(
              value: index,
              groupValue: selectedAnswer,
              title: Text(question.options[index]),
              onChanged: (value) {
                setState(() {
                  selectedAnswer = value;
                });
              },
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed:
            selectedAnswer == null ? null : _nextQuestion,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}
