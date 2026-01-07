import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_screen.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_model.dart';

class AIExplanationScreen extends StatefulWidget {
  final String userId;

  const AIExplanationScreen({super.key, required this.userId});

  @override
  State<AIExplanationScreen> createState() => _AIExplanationScreenState();
}

class _AIExplanationScreenState extends State<AIExplanationScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  Map<String, double> _subjectScores = {};
  List<String> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjectsAndScores();
  }

  Future<void> _loadSubjectsAndScores() async {
    final subjects = await _firestoreService.getSubjects();
    final scores = await _firestoreService.getUserAverageScores(widget.userId);

    // Sort subjects by lowest score first (highest priority)
    subjects.sort((a, b) {
      final scoreA = scores[a] ?? 0.0;
      final scoreB = scores[b] ?? 0.0;
      return scoreA.compareTo(scoreB);
    });

    setState(() {
      _subjects = subjects;
      _subjectScores = scores;
      _isLoading = false;
    });
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return Colors.red;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _determineDifficulty(double avgScore) {
    if (avgScore >= 80) return 'Hard';
    if (avgScore >= 50) return 'Medium';
    return 'Easy';
  }

  String _determinePriority(double avgScore) {
    if (avgScore < 50) return 'HIGH';
    if (avgScore < 70) return 'MEDIUM';
    return 'LOW';
  }

  Future<void> _startQuiz(String subject, String difficulty) async {
    setState(() => _isLoading = true);

    final questions = await _firestoreService.getQuestions(subject, difficulty);

    setState(() => _isLoading = false);

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No questions available for this subject/difficulty')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizQuestionScreen(
          userId: widget.userId,
          subject: subject,
          difficulty: difficulty,
          questions: questions,
          isAIMode: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Find the subject with the highest priority (lowest score)
    String highestPrioritySubject = '';
    double lowestScore = 100.0;
    if (_subjects.isNotEmpty) {
      for (var subject in _subjects) {
        final score = _subjectScores[subject] ?? 0.0;
        if (score < lowestScore) {
          lowestScore = score;
          highestPrioritySubject = subject;
        }
      }
    }
    final recommendedDifficulty = _determineDifficulty(lowestScore);
    final priorityLevel = _determinePriority(lowestScore);

    return Scaffold(
      body: Column(
        children: [
          // Curved header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB14DFF), Color(0xFFFF4D8D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back arrow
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
                const SizedBox(width: 12),

                // AI Recommendations title aligned with arrow
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SizedBox(height: 4),
                      Text(
                        'AI Recommendations',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'See which subjects need your attention and start quizzes at the recommended difficulty.',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Highlight box for highest priority subject
          if (highestPrioritySubject.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Priority Subject: $highestPrioritySubject',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Recommended Difficulty: $recommendedDifficulty',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Priority Level: $priorityLevel',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _getPriorityColor(priorityLevel)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You should focus on this subject first to improve your score.',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // List of all subjects
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                itemCount: _subjects.length,
                itemBuilder: (context, index) {
                  final subject = _subjects[index];
                  final avgScore = _subjectScores[subject] ?? 0.0;
                  final difficulty = _determineDifficulty(avgScore);
                  final priority = _determinePriority(avgScore);

                  return GestureDetector(
                    onTap: () => _startQuiz(subject, difficulty),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Subject & difficulty with colored tag
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                subject,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getDifficultyColor(difficulty),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  difficulty,
                                  style: const TextStyle(
                                      color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Avg Score: ${avgScore.toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 12),

                          // Full-width Priority bar
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(priority),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                'Priority: $priority',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
