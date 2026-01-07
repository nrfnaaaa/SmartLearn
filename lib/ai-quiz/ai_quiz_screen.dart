import 'package:flutter/material.dart';
import '../firestore_service.dart';
import 'quiz_question_screen.dart';

class AIQuizScreen extends StatefulWidget {
  final String userId;

  const AIQuizScreen({super.key, required this.userId});

  @override
  State<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends State<AIQuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  Map<String, dynamic>? _recommendation;

  @override
  void initState() {
    super.initState();
    _loadRecommendation();
  }

  Future<void> _loadRecommendation() async {
    try {
      final recommendation = await _firestoreService.getAIRecommendation(widget.userId);
      setState(() {
        _recommendation = recommendation;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching AI recommendation: $e')),
      );
    }
  }

  Future<void> _startAIQuiz() async {
    if (_recommendation == null) return;

    final subject = _recommendation!['subject'] ?? 'Unknown';
    final difficulty = _recommendation!['difficulty'] ?? 'Medium';

    final questions = await _firestoreService.getQuestions(subject, difficulty);

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No questions found for recommended quiz')),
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
          userId: widget.userId,
          isAIMode: true, // Important: AI mode flag
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Recommendation'), backgroundColor: const Color(0xFFB14DFF)),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _recommendation != null
                    ? 'We recommend practising ${_recommendation!['subject']} at ${_recommendation!['difficulty']} difficulty.'
                    : 'No recommendation available',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _startAIQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B6CFF),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Start Quiz', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
