import 'package:flutter/material.dart';
import 'package:se_lab_project/firestore_service.dart';
import 'package:se_lab_project/recommendation-engine/recommendation_service.dart';
import 'package:se_lab_project/recommendation-engine/recommendation_model.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_screen.dart';
import 'package:se_lab_project/ai-quiz/ai_explanation_screen.dart';

class AIQuizScreen extends StatefulWidget {
  final String userId;

  const AIQuizScreen({super.key, required this.userId});

  @override
  State<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends State<AIQuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool isLoading = true;
  List<AIRecommendation> recommendations = [];
  String confidenceScore = "65%";
  DateTime lastUpdated = DateTime.now();
  QuizRecommendation? singleRecommendation;

  @override
  void initState() {
    super.initState();
    _fetchAllRecommendations();
  }

  Future<void> _fetchAllRecommendations() async {
    setState(() => isLoading = true);

    try {
      // Fetch both types of recommendations
      final aiRecs = await RecommendationService.getAIRecommendations();
      final singleRec = await RecommendationService.getRecommendation();

      setState(() {
        recommendations = aiRecs;
        singleRecommendation = singleRec;

        // Calculate confidence based on data
        final distinctSubjects = aiRecs.length;
        confidenceScore = RecommendationService.calculateConfidenceScore(
          aiRecs.length * 2, // Estimate attempts
          distinctSubjects,
        );
      });

    } catch (e) {
      print('Error fetching recommendations: $e');
      recommendations = RecommendationService.getDefaultRecommendations();
      singleRecommendation = QuizRecommendation(
        topic: 'Mathematics',
        difficulty: 'Easy',
        reason: 'Error loading recommendations',
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToExplanation(AIRecommendation recommendation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AIExplanationScreen(
          userId: widget.userId,
          recommendation: {
            'subject': recommendation.subject,
            'difficulty': recommendation.recommendedDifficulty,
            'averageScore': recommendation.currentScore.toDouble(),
            'priority': recommendation.priority,
            'targetScore': recommendation.targetScore,
            'description': recommendation.description,
          },
        ),
      ),
    );
  }

  void _navigateToQuickStartExplanation() {
    if (singleRecommendation != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AIExplanationScreen(
            userId: widget.userId,
            recommendation: {
              'subject': singleRecommendation!.topic,
              'difficulty': singleRecommendation!.difficulty,
              'averageScore': 0.0,
              'reason': singleRecommendation!.reason,
            },
          ),
        ),
      );
    }
  }

  String _getPriorityColor(String priority) {
    switch (priority) {
      case "HIGH":
        return "0xFFFF6B6B";
      case "MEDIUM":
        return "0xFFFFA726";
      case "LOW":
        return "0xFF66BB6A";
      default:
        return "0xFF757575";
    }
  }

  Color _getPriorityBackground(String priority) {
    switch (priority) {
      case "HIGH":
        return const Color(0xFFFFEBEE);
      case "MEDIUM":
        return const Color(0xFFFFF3E0);
      case "LOW":
        return const Color(0xFFE8F5E9);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _getButtonColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case "easy":
        return Colors.green;
      case "medium":
        return Colors.orange;
      case "hard":
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("AI Recommendations"),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A6CF7), Color(0xFF9A00FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          "Personalized learning path based on your performance",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "AI Analysis Complete",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    singleRecommendation != null
                        ? singleRecommendation!.reason
                        : "Based on your last quizzes, we've identified areas for improvement and created a personalized learning plan.",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInfoChip(
                        icon: Icons.psychology,
                        label: "Confidence: $confidenceScore",
                      ),
                      const SizedBox(width: 12),
                      _buildInfoChip(
                        icon: Icons.update,
                        label: "Updated: ${_formatDate(lastUpdated)}",
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Quick Start Card
            if (singleRecommendation != null) ...[
              const SizedBox(height: 16),
              _buildQuickStartCard(),
            ],

            const SizedBox(height: 24),

            // Priority Recommendations Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                "Priority Recommendations",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),

            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                "Start with high priority subjects first for maximum improvement",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Recommendations List
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: recommendations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final rec = recommendations[index];
                return _buildRecommendationCard(rec);
              },
            ),

            const SizedBox(height: 24),

            // Additional Options
            _buildAdditionalOptions(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStartCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.flash_on, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Quick Start",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "AI suggests: ${singleRecommendation!.topic} (${singleRecommendation!.difficulty})",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _navigateToQuickStartExplanation,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Start Now"),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(AIRecommendation recommendation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getPriorityBackground(recommendation.priority),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subject and Priority Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Color(int.parse(_getPriorityColor(recommendation.priority))),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      recommendation.priority,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    recommendation.subject,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
              _buildSubjectIcon(recommendation.subject),
            ],
          ),

          const SizedBox(height: 12),

          // Description
          Text(
            recommendation.description,
            style: const TextStyle(
              color: Color(0xFF666666),
              fontSize: 14,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          // Progress and Target
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Current",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${recommendation.currentScore}%",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),

              // Progress Bar
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: recommendation.currentScore / 100,
                        backgroundColor: Colors.grey[200],
                        color: Color(int.parse(_getPriorityColor(recommendation.priority))),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Current",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            "Target",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "Target",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${recommendation.targetScore}%",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Start Quiz Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _navigateToExplanation(recommendation),
              style: ElevatedButton.styleFrom(
                backgroundColor: _getButtonColor(recommendation.recommendedDifficulty),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                "Start ${recommendation.recommendedDifficulty} Quiz",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectIcon(String subject) {
    IconData icon;
    Color color;

    switch (subject.toLowerCase()) {
      case 'physics':
        icon = Icons.science;
        color = Colors.blue;
        break;
      case 'chemistry':
        icon = Icons.biotech;
        color = Colors.green;
        break;
      case 'computer science':
        icon = Icons.computer;
        color = Colors.purple;
        break;
      case 'mathematics':
        icon = Icons.calculate;
        color = Colors.orange;
        break;
      case 'biology':
        icon = Icons.eco;
        color = Colors.green;
        break;
      case 'english':
        icon = Icons.menu_book;
        color = Colors.red;
        break;
      default:
        icon = Icons.school;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildAdditionalOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "More Options",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 12),

        // Custom Quiz Card
        GestureDetector(
          onTap: () {
            // Navigate to custom quiz screen
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune, color: Color(0xFF2196F3)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Custom Quiz",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Create your own quiz with custom topics and difficulty",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Review Mistakes Card
        GestureDetector(
          onTap: () {
            // Navigate to review mistakes screen
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.replay, color: Color(0xFFFF9800)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Review Mistakes",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Revisit questions you answered incorrectly",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    if (date.day == DateTime.now().day) return "Today";
    if (date.day == DateTime.now().subtract(const Duration(days: 1)).day) return "Yesterday";
    return "${date.day}/${date.month}/${date.year}";
  }
}