import 'dart:math';
import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_screen.dart';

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
    final scores =
    await _firestoreService.getUserAverageScores(widget.userId);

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

    final allQuestions =
    await _firestoreService.getQuestions(subject, difficulty);

    setState(() => _isLoading = false);

    if (allQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('No questions available for this subject/difficulty'),
        ),
      );
      return;
    }

    allQuestions.shuffle(Random());
    final questions =
    allQuestions.length > 6 ? allQuestions.take(6).toList() : allQuestions;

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

    String highestPrioritySubject = '';
    double lowestScore = 100.0;

    for (final subject in _subjects) {
      final score = _subjectScores[subject] ?? 0.0;
      if (score < lowestScore) {
        lowestScore = score;
        highestPrioritySubject = subject;
      }
    }

    final recommendedDifficulty = _determineDifficulty(lowestScore);
    final priorityLevel = _determinePriority(lowestScore);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Column(
        children: [
          SafeArea(
            bottom: false, // protect top only
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFB14DFF), Color(0xFFFF4D8D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Text(
                          'AI Recommendations',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Personalized learning paths based on your performance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (highestPrioritySubject.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9A00FF), Color(0xFFFF3D9A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome,
                      color: Colors.white, size: 34),
                  const SizedBox(height: 12),
                  const Text(
                    'AI Recommendation',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your average score in $highestPrioritySubject is '
                        '${lowestScore.toStringAsFixed(1)}%. '
                        'Based on this, we recommend practicing at '
                        '$recommendedDifficulty difficulty to improve your performance.',
                    style: const TextStyle(
                        color: Colors.white70, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Priority: $priorityLevel',
                    style: TextStyle(
                      color: _getPriorityColor(priorityLevel),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Text(subject,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color:
                                  _getDifficultyColor(difficulty),
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),
                                child: Text(
                                  difficulty,
                                  style: const TextStyle(
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Avg Score: ${avgScore.toStringAsFixed(1)}%',
                            style:
                            const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(priority),
                              borderRadius:
                              BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                'Priority: $priority',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                    FontWeight.bold),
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