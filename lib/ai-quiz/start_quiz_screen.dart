import 'dart:math';
import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'quiz_question_screen.dart' as question_screen;

class StartQuizScreen extends StatefulWidget {
  final String userId;

  const StartQuizScreen({super.key, required this.userId});

  @override
  State<StartQuizScreen> createState() => _StartQuizScreenState();
}

class _StartQuizScreenState extends State<StartQuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String selectedSubject = '';

  Future<void> _startQuiz(String difficulty) async {
    final cleanSubject = selectedSubject.trim();
    final cleanDifficulty = difficulty.trim();

    try {
      final allQuestions =
      await _firestoreService.getQuestions(cleanSubject, cleanDifficulty);

      if (allQuestions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'No questions found for $cleanSubject ($cleanDifficulty)'),
          ),
        );
        return;
      }

      allQuestions.shuffle(Random());
      final questions = allQuestions.take(6).toList();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => question_screen.QuizQuestionScreen(
            questions: questions,
            subject: cleanSubject,
            difficulty: cleanDifficulty,
            userId: widget.userId,
            isAIMode: false, // Normal quiz mode
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading quiz: $e')),
      );
    }
  }

  Future<List<String>> _fetchSubjects() async {
    return await _firestoreService.getSubjects();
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
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back arrow and title in the same row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            'Start a Quiz',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Subtitle
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Choose a topic and difficulty to begin your learning journey',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Select Topic',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              FutureBuilder<List<String>>(
                future: _fetchSubjects(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('No subjects available'),
                    );
                  }

                  final subjects = snapshot.data!;
                  if (selectedSubject.isEmpty) selectedSubject = subjects.first;

                  return Column(
                    children: subjects.map((subject) {
                      IconData icon;
                      Color color;
                      switch (subject.toLowerCase()) {
                        case 'mathematics':
                          icon = Icons.calculate;
                          color = Colors.blue;
                          break;
                        case 'physics':
                          icon = Icons.science;
                          color = Colors.green;
                          break;
                        case 'computer science':
                          icon = Icons.computer;
                          color = Colors.purple;
                          break;
                        case 'chemistry':
                          icon = Icons.biotech;
                          color = Colors.orange;
                          break;
                        case 'biology':
                          icon = Icons.psychology; // DNA/brain icon for biology
                          color = Colors.pink; // Pink color for biology
                          break;
                        case 'english':
                          icon = Icons.language; // Language icon for English
                          color = Colors.teal; // Teal color for English
                          break;
                        default:
                          icon = Icons.book;
                          color = Colors.grey;
                      }
                      return _buildSubjectCard(subject, icon, color);
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Then Choose Difficulty',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _buildDifficultyCard(
                title: 'Easy',
                subtitle: 'Perfect for beginners',
                color: const Color(0xFFE6F7EC),
                buttonColor: Colors.green,
              ),
              _buildDifficultyCard(
                title: 'Medium',
                subtitle: 'Challenge yourself',
                color: const Color(0xFFFFF3E0),
                buttonColor: Colors.orange,
              ),
              _buildDifficultyCard(
                title: 'Hard',
                subtitle: 'Expert level',
                color: const Color(0xFFFFEBEE),
                buttonColor: Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(String subject, IconData icon, Color color) {
    final isSelected = selectedSubject == subject;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: () => setState(() => selectedSubject = subject),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }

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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: selectedSubject.isEmpty ? null : () => _startQuiz(title),
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Start'),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}