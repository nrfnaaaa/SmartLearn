import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import 'quiz_result_screen.dart';

class QuizQuestionScreen extends StatefulWidget {
  final List<QuizQuestion> questions;

  const QuizQuestionScreen({super.key, required this.questions});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;

  void nextQuestion() {
    if (selectedAnswer ==
        widget.questions[currentIndex].correctAnswerIndex) {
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
            score: score,
            total: widget.questions.length,
            topic: widget.questions.first.topic,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentIndex];

    return Scaffold(
      appBar: AppBar(title: const Text("Quiz")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question ${currentIndex + 1}/${widget.questions.length}",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Text(
              question.question,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            ...List.generate(question.options.length, (index) {
              return RadioListTile<int>(
                title: Text(question.options[index]),
                value: index,
                groupValue: selectedAnswer,
                onChanged: (value) {
                  setState(() => selectedAnswer = value);
                },
              );
            }),

            const Spacer(),

            ElevatedButton(
              onPressed: selectedAnswer == null ? null : nextQuestion,
              child: Text(
                currentIndex == widget.questions.length - 1
                    ? "Finish Quiz"
                    : "Next",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
