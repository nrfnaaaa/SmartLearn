import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'quiz_question_screen.dart';

class StartQuizScreen extends StatefulWidget {
  final String userId; // ✅ PASS FROM DASHBOARD

  const StartQuizScreen({
    super.key,
    required this.userId,
  });

  @override
  State<StartQuizScreen> createState() => _StartQuizScreenState();
}

class _StartQuizScreenState extends State<StartQuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  String selectedSubject = 'Mathematics';

  /// 🔹 START QUIZ (SAFE + DEBUG)
  Future<void> _startQuiz(String difficulty) async {
    final cleanSubject = selectedSubject.trim();
    final cleanDifficulty = difficulty.trim();

    debugPrint('START QUIZ PRESSED');
    debugPrint('User: ${widget.userId}');
    debugPrint('Subject: "$cleanSubject"');
    debugPrint('Difficulty: "$cleanDifficulty"');

    try {
      final questions = await _firestoreService.getQuestions(
        cleanSubject,
        cleanDifficulty,
      );

      debugPrint('Questions found: ${questions.length}');

      if (questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No questions found for $cleanSubject ($cleanDifficulty)',
            ),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuizQuestionScreen(
            questions: questions,
            subject: cleanSubject,
            difficulty: cleanDifficulty,
            userId: widget.userId, // ✅ VERY IMPORTANT
          ),
        ),
      );
    } catch (e) {
      debugPrint('🔥 ERROR START QUIZ: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading quiz: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start a Quiz',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Choose a topic and difficulty to begin your learning journey',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// 🔹 AI RECOMMENDATION (STATIC UI)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB14DFF), Color(0xFFFF4D8D)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Recommendation',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Based on your recent performance, we recommend practising Physics at Medium difficulty',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedSubject = 'Physics';
                          });
                          _startQuiz('Medium');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepPurple,
                        ),
                        child: const Text('Start Recommended Quiz'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 SELECT TOPIC
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Select Topic',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 12),

              _buildSubjectCard('Mathematics', Icons.calculate, Colors.blue),
              _buildSubjectCard('Computer Science', Icons.computer, Colors.purple),
              _buildSubjectCard('Physics', Icons.science, Colors.green),
              _buildSubjectCard('Chemistry', Icons.biotech, Colors.orange),

              const SizedBox(height: 24),

              /// 🔹 DIFFICULTY
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Then Choose Difficulty',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 12),

              _buildDifficultyCard(
                title: 'Easy',
                subtitle: 'Perfect for beginners',
                color: Color(0xFFE6F7EC),
                buttonColor: Colors.green,
              ),
              _buildDifficultyCard(
                title: 'Medium',
                subtitle: 'Challenge yourself',
                color: Color(0xFFFFF3E0),
                buttonColor: Colors.orange,
              ),
              _buildDifficultyCard(
                title: 'Hard',
                subtitle: 'Expert level',
                color: Color(0xFFFFEBEE),
                buttonColor: Colors.red,
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 SUBJECT CARD
  Widget _buildSubjectCard(
      String subject,
      IconData icon,
      Color color,
      ) {
    final isSelected = selectedSubject == subject;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedSubject = subject;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  subject,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Colors.green),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 DIFFICULTY CARD
  Widget _buildDifficultyCard({
    required String title,
    required String subtitle,
    required Color color,
    required Color buttonColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _startQuiz(title),
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
              ),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
