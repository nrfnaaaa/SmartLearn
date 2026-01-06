import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_model.dart';
import 'package:se_lab_project/ai-quiz/quiz_result_screen.dart';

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
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  int _score = 0;
  bool _isSaving = false;
  List<bool> _isCorrect = [];

  /// 🔹 SAVE QUIZ RESULT TO FIRESTORE (FIXED VERSION)
  Future<void> _saveQuizResult() async {
    try {
      setState(() {
        _isSaving = true;
      });

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return;
      }

      print('👤 Current user:');
      print('  Email: ${user.email}');
      print('  UID: ${user.uid}');

      final totalQuestions = widget.questions.length;
      final percentage = ((_score / totalQuestions) * 100).round();

      final quizData = {
        'userId': user.email, // Store email for readability
        'userUid': user.uid,  // Store UID for security rules
        'subject': widget.subject,
        'difficulty': widget.difficulty,
        'score': _score,
        'total': totalQuestions,
        'percentage': percentage,
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('📝 Attempting to save quiz data:');
      print(quizData);

      final docRef = await FirebaseFirestore.instance
          .collection('quiz_results')
          .add(quizData);

      print('✅ Quiz result saved! Document ID: ${docRef.id}');

      // Verify it was saved
      final savedDoc = await docRef.get();
      print('📋 Saved document data:');
      print(savedDoc.data());

    } catch (e) {
      print('❌ Error saving quiz result: $e');
      print('📋 Error details: ${e.toString()}');

      // Show detailed error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save result: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  /// 🔹 SUBMIT ANSWER AND MOVE TO NEXT QUESTION
  void _submitAnswer() {
    if (_selectedAnswer == null) return;

    final currentQuestion = widget.questions[_currentQuestionIndex];
    final isCorrect = _selectedAnswer == currentQuestion.correctAnswer;

    setState(() {
      _isCorrect.add(isCorrect);
      if (isCorrect) _score++;
    });

    // Move to next question or finish quiz
    if (_currentQuestionIndex < widget.questions.length - 1) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _currentQuestionIndex++;
            _selectedAnswer = null;
          });
        }
      });
    } else {
      // Quiz completed - save result and show results screen
      _saveQuizResult().then((_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => QuizResultScreen(
                quizTitle: '${widget.subject} Quiz',
                score: _score,
                total: widget.questions.length,
                subject: widget.subject,
                difficulty: widget.difficulty,
                userId: widget.userId,
              ),
            ),
          );
        }
      });
    }
  }

  /// 🔹 BUILD QUESTION CARD
  Widget _buildQuestionCard() {
    final question = widget.questions[_currentQuestionIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question number and progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1}/${widget.questions.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Question text
          Text(
            question.question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          // Options
          Column(
            children: question.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;

              final isSelected = _selectedAnswer == index;
              final isSubmitted = _selectedAnswer != null;
              final isCorrectAnswer = index == question.correctAnswer;

              Color backgroundColor = Colors.white;
              Color borderColor = Colors.grey.shade300;

              if (isSelected) {
                backgroundColor = isCorrectAnswer ? Colors.green.shade100 : Colors.red.shade100;
                borderColor = isCorrectAnswer ? Colors.green : Colors.red;
              } else if (isSubmitted && isCorrectAnswer) {
                backgroundColor = Colors.green.shade50;
                borderColor = Colors.green.shade300;
              }

              return GestureDetector(
                onTap: () {
                  if (!isSubmitted) {
                    setState(() {
                      _selectedAnswer = index;
                    });
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderColor,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isCorrectAnswer ? Colors.green : Colors.red)
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + index), // A, B, C, D
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          option,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      if (isSubmitted && isCorrectAnswer)
                        const Icon(Icons.check_circle, color: Colors.green),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Submit/Next button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedAnswer == null || _isSaving ? null : _submitAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B6CFF),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Text(
                _currentQuestionIndex < widget.questions.length - 1
                    ? 'Next Question'
                    : 'Finish Quiz',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 BUILD PROGRESS INDICATOR
  Widget _buildProgressIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: List.generate(widget.questions.length, (index) {
          final isCurrent = index == _currentQuestionIndex;
          final isPast = index < _currentQuestionIndex;
          final wasCorrect = index < _isCorrect.length ? _isCorrect[index] : false;

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 6,
              decoration: BoxDecoration(
                color: isCurrent
                    ? Colors.blue
                    : isPast
                    ? (wasCorrect ? Colors.green : Colors.red)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.subject} Quiz (${widget.difficulty})'),
        backgroundColor: const Color(0xFF5B6CFF),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Leave Quiz?'),
                content: const Text('Your progress will be lost if you leave the quiz.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('Leave'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(),

            // Question card
            Expanded(child: _buildQuestionCard()),

            const SizedBox(height: 20),

            // Quiz info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(
                    icon: Icons.subject,
                    label: widget.subject,
                  ),
                  _buildInfoItem(
                    icon: Icons.speed,
                    label: widget.difficulty,
                  ),
                  _buildInfoItem(
                    icon: Icons.quiz,
                    label: '${widget.questions.length} Qs',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String label}) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}