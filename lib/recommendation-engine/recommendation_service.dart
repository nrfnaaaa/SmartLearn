import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:se_lab_project/recommendation-engine/recommendation_model.dart';

class RecommendationService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Get single recommendation based on user's quiz history
  static Future<QuizRecommendation?> getRecommendation() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final userEmail = user.email;
      final userUid = user.uid;

      if (userEmail == null) return null;

      // Fetch last 5 quiz attempts - check both email and UID
      QuerySnapshot snapshot;

      // Try email first
      try {
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .orderBy('createdAt', descending: true)
            .limit(5)
            .get();

        if (snapshot.docs.isEmpty) {
          // Try UID as fallback
          snapshot = await _firestore
              .collection('quiz_results')
              .where('userUid', isEqualTo: userUid)
              .orderBy('createdAt', descending: true)
              .limit(5)
              .get();
        }
      } catch (e) {
        // If ordering fails, try without order
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .limit(5)
            .get();
      }

      if (snapshot.docs.isEmpty) {
        return QuizRecommendation(
          topic: 'Physics',
          difficulty: 'Easy',
          reason: 'No previous attempts found. Start with Physics to build foundation.',
        );
      }

      return _processRecommendation(snapshot.docs);

    } catch (e) {
      print('Error getting single recommendation: $e');
      return QuizRecommendation(
        topic: 'Physics',
        difficulty: 'Easy',
        reason: 'Start learning with Physics basics.',
      );
    }
  }

  static QuizRecommendation _processRecommendation(List<QueryDocumentSnapshot> docs) {
    Map<String, double> subjectScores = {};
    Map<String, int> subjectAttempts = {};

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final subject = data['subject'] ?? 'Unknown';
      final score = data['score']?.toDouble() ?? 0;
      final total = data['total']?.toDouble() ?? 1;

      if (total > 0) {
        final accuracy = score / total;
        subjectScores[subject] = (subjectScores[subject] ?? 0) + accuracy;
        subjectAttempts[subject] = (subjectAttempts[subject] ?? 0) + 1;
      }
    }

    if (subjectScores.isEmpty) {
      return QuizRecommendation(
        topic: 'Physics',
        difficulty: 'Easy',
        reason: 'Start with Physics to build foundation.',
      );
    }

    // Find weakest subject (lowest average score)
    String weakestSubject = '';
    double lowestScore = double.infinity;

    for (final entry in subjectScores.entries) {
      final subject = entry.key;
      final totalScore = entry.value;
      final attempts = subjectAttempts[subject] ?? 1;
      final averageScore = totalScore / attempts;

      if (averageScore < lowestScore) {
        lowestScore = averageScore;
        weakestSubject = subject;
      }
    }

    // Determine recommended difficulty based on performance
    String recommendedDifficulty;
    if (lowestScore < 0.6) { // Less than 60%
      recommendedDifficulty = 'Easy';
    } else if (lowestScore < 0.8) { // 60-80%
      recommendedDifficulty = 'Medium';
    } else { // Above 80%
      recommendedDifficulty = 'Hard';
    }

    return QuizRecommendation(
      topic: weakestSubject,
      difficulty: recommendedDifficulty,
      reason: 'Based on your past performance in $weakestSubject (${(lowestScore * 100).toInt()}% average).',
    );
  }

  /// Get multiple AI recommendations for all subjects
  static Future<List<AIRecommendation>> getAIRecommendations() async {
    final user = _auth.currentUser;
    if (user == null) return getDefaultRecommendations();

    try {
      final userEmail = user.email;
      final userUid = user.uid;

      if (userEmail == null) return getDefaultRecommendations();

      // Fetch user's quiz history - try email first
      QuerySnapshot snapshot;

      try {
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .orderBy('createdAt', descending: true)
            .limit(20)
            .get();

        if (snapshot.docs.isEmpty) {
          // Fallback to UID
          snapshot = await _firestore
              .collection('quiz_results')
              .where('userUid', isEqualTo: userUid)
              .orderBy('createdAt', descending: true)
              .limit(20)
              .get();
        }
      } catch (e) {
        print('Error with ordered query: $e');
        // If query fails, try without ordering
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .get();
      }

      if (snapshot.docs.isEmpty) {
        return getDefaultRecommendations();
      }

      // Organize data by subject
      final Map<String, List<double>> subjectScores = {};
      final Map<String, int> subjectAttempts = {};
      final Map<String, List<String>> subjectDifficulties = {};
      final Map<String, DateTime> lastAttemptDates = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final subject = data['subject'] ?? 'Unknown';
        final score = data['score']?.toDouble() ?? 0;
        final total = data['total']?.toDouble() ?? 1;
        final difficulty = data['difficulty']?.toString() ?? 'Medium';
        final createdAt = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

        if (total > 0) {
          final percentage = (score / total * 100).roundToDouble();

          // Initialize lists if needed
          if (!subjectScores.containsKey(subject)) {
            subjectScores[subject] = [];
            subjectDifficulties[subject] = [];
          }

          // Store data
          subjectScores[subject]!.add(percentage);
          subjectAttempts[subject] = (subjectAttempts[subject] ?? 0) + 1;
          subjectDifficulties[subject]!.add(difficulty);

          // Track last attempt date
          if (!lastAttemptDates.containsKey(subject) ||
              createdAt.isAfter(lastAttemptDates[subject]!)) {
            lastAttemptDates[subject] = createdAt;
          }
        }
      }

      return _generateRecommendationsFromData(
        subjectScores,
        subjectAttempts,
        subjectDifficulties,
        lastAttemptDates,
      );

    } catch (e) {
      print('Error getting AI recommendations: $e');
      return getDefaultRecommendations();
    }
  }

  static List<AIRecommendation> _generateRecommendationsFromData(
      Map<String, List<double>> subjectScores,
      Map<String, int> subjectAttempts,
      Map<String, List<String>> subjectDifficulties,
      Map<String, DateTime> lastAttemptDates,
      ) {
    final recommendations = <AIRecommendation>[];
    final now = DateTime.now();

    // Analyze each subject
    for (final entry in subjectScores.entries) {
      final subject = entry.key;
      final scores = entry.value;
      final attempts = subjectAttempts[subject] ?? 1;
      final difficulties = subjectDifficulties[subject] ?? ['Medium'];
      final lastAttempt = lastAttemptDates[subject];

      // Calculate average score
      final averageScore = scores.reduce((a, b) => a + b) / scores.length;

      // Determine most common difficulty
      final difficultyFrequency = <String, int>{};
      for (final diff in difficulties) {
        difficultyFrequency[diff] = (difficultyFrequency[diff] ?? 0) + 1;
      }
      final mostCommonDifficulty = difficultyFrequency.entries.isNotEmpty
          ? difficultyFrequency.entries.reduce((a, b) => a.value > b.value ? a : b).key
          : 'Medium';

      // Calculate days since last attempt
      final daysSinceLastAttempt = lastAttempt != null
          ? now.difference(lastAttempt).inDays
          : 999;

      // Generate recommendation
      String priority;
      String description;
      String recommendedDifficulty;
      int targetScore;

      // Priority based on score
      if (averageScore < 60) {
        priority = "HIGH";
        description = "Low performance detected (${averageScore.round()}%). Focus on fundamental concepts.";
        recommendedDifficulty = "Easy";
        targetScore = 75;
      } else if (averageScore < 85) {
        priority = "MEDIUM";
        description = "Moderate performance (${averageScore.round()}%). Build confidence with practice.";
        recommendedDifficulty = mostCommonDifficulty;
        targetScore = 85;
      } else {
        priority = "LOW";
        description = "Strong performance (${averageScore.round()}%). Challenge yourself with advanced topics.";

        // Suggest next difficulty level
        if (mostCommonDifficulty == "Easy") {
          recommendedDifficulty = "Medium";
        } else if (mostCommonDifficulty == "Medium") {
          recommendedDifficulty = "Hard";
        } else {
          recommendedDifficulty = "Hard";
        }
        targetScore = 95;
      }

      // Adjust for recency
      if (daysSinceLastAttempt > 30) {
        priority = "HIGH";
        description = "Haven't practiced in over a month. Time for review!\n$description";
      } else if (daysSinceLastAttempt > 14) {
        if (priority != "HIGH") priority = "MEDIUM";
        description = "Haven't practiced in 2 weeks. Good time to revisit.\n$description";
      }

      // Adjust for number of attempts
      if (attempts < 3) {
        description = "Limited practice data ($attempts attempts). Try more questions for better recommendations.\n$description";
      }

      recommendations.add(AIRecommendation(
        subject: subject,
        priority: priority,
        description: description,
        currentScore: averageScore.round(),
        targetScore: targetScore,
        recommendedDifficulty: recommendedDifficulty,
      ));
    }

    // Add subjects the user hasn't tried yet
    final allSubjects = ['Physics', 'Mathematics', 'Computer Science', 'Chemistry', 'Biology', 'English'];
    for (final subject in allSubjects) {
      if (!subjectScores.containsKey(subject)) {
        recommendations.add(AIRecommendation(
          subject: subject,
          priority: "MEDIUM",
          description: "New subject! Start learning to expand your knowledge base.",
          currentScore: 0,
          targetScore: 75,
          recommendedDifficulty: "Easy",
        ));
      }
    }

    // Sort by priority (HIGH first), then by current score (lowest first)
    recommendations.sort((a, b) {
      final priorityOrder = {"HIGH": 0, "MEDIUM": 1, "LOW": 2};
      final priorityA = priorityOrder[a.priority]!;
      final priorityB = priorityOrder[b.priority]!;

      if (priorityA != priorityB) return priorityA.compareTo(priorityB);
      return a.currentScore.compareTo(b.currentScore);
    });

    return recommendations;
  }

  static List<AIRecommendation> getDefaultRecommendations() {
    return [
      AIRecommendation(
        subject: "Physics",
        priority: "HIGH",
        description: "No quiz history found. Start with Physics fundamentals.",
        currentScore: 0,
        targetScore: 75,
        recommendedDifficulty: "Easy",
      ),
      AIRecommendation(
        subject: "Mathematics",
        priority: "MEDIUM",
        description: "Build problem-solving skills with practice questions.",
        currentScore: 0,
        targetScore: 85,
        recommendedDifficulty: "Medium",
      ),
      AIRecommendation(
        subject: "Computer Science",
        priority: "LOW",
        description: "Challenge yourself with programming concepts.",
        currentScore: 0,
        targetScore: 95,
        recommendedDifficulty: "Hard",
      ),
    ];
  }

  /// Calculate confidence score based on data quality
  static String calculateConfidenceScore(int totalAttempts, int distinctSubjects) {
    if (totalAttempts >= 15 && distinctSubjects >= 4) return "96%";
    if (totalAttempts >= 10 && distinctSubjects >= 3) return "90%";
    if (totalAttempts >= 5 && distinctSubjects >= 2) return "82%";
    if (totalAttempts >= 2) return "75%";
    return "65%";
  }

  /// Get user's quiz statistics
  static Future<Map<String, dynamic>> getUserQuizStats() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final userEmail = user.email;
      final userUid = user.uid;

      if (userEmail == null) return {};

      // Try email first, then UID
      QuerySnapshot snapshot;
      try {
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .get();

        if (snapshot.docs.isEmpty) {
          snapshot = await _firestore
              .collection('quiz_results')
              .where('userUid', isEqualTo: userUid)
              .get();
        }
      } catch (e) {
        print('Error getting stats: $e');
        return {};
      }

      if (snapshot.docs.isEmpty) {
        return {
          'totalAttempts': 0,
          'averageScore': 0,
          'bestSubject': 'None',
          'weakestSubject': 'None',
          'totalSubjects': 0,
        };
      }

      int totalAttempts = snapshot.docs.length;
      double totalScore = 0;
      Map<String, double> subjectScores = {};
      Map<String, int> subjectAttempts = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final score = data['score']?.toDouble() ?? 0;
        final total = data['total']?.toDouble() ?? 1;
        final subject = data['subject'] ?? 'Unknown';

        if (total > 0) {
          final percentage = (score / total) * 100;
          totalScore += percentage;

          subjectScores[subject] = (subjectScores[subject] ?? 0) + percentage;
          subjectAttempts[subject] = (subjectAttempts[subject] ?? 0) + 1;
        }
      }

      // Calculate averages
      final averageScore = totalAttempts > 0 ? (totalScore / totalAttempts) : 0;

      // Find best and weakest subjects
      String bestSubject = 'None';
      double bestScore = 0;
      String weakestSubject = 'None';
      double weakestScore = 100;

      for (final entry in subjectScores.entries) {
        final subject = entry.key;
        final totalScoreForSubject = entry.value;
        final attempts = subjectAttempts[subject] ?? 1;
        final average = totalScoreForSubject / attempts;

        if (average > bestScore) {
          bestScore = average;
          bestSubject = subject;
        }
        if (average < weakestScore) {
          weakestScore = average;
          weakestSubject = subject;
        }
      }

      return {
        'totalAttempts': totalAttempts,
        'averageScore': averageScore.round(),
        'bestSubject': bestSubject,
        'bestScore': bestScore.round(),
        'weakestSubject': weakestSubject,
        'weakestScore': weakestScore.round(),
        'totalSubjects': subjectScores.length,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {};
    }
  }

  /// Get recent quiz attempts
  static Future<List<Map<String, dynamic>>> getRecentAttempts({int limit = 5}) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final userEmail = user.email;
      final userUid = user.uid;

      if (userEmail == null) return [];

      QuerySnapshot snapshot;
      try {
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get();

        if (snapshot.docs.isEmpty) {
          snapshot = await _firestore
              .collection('quiz_results')
              .where('userUid', isEqualTo: userUid)
              .orderBy('createdAt', descending: true)
              .limit(limit)
              .get();
        }
      } catch (e) {
        print('Error getting recent attempts: $e');
        return [];
      }

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'subject': data['subject'] ?? 'Unknown',
          'difficulty': data['difficulty'] ?? 'Medium',
          'score': data['score'] ?? 0,
          'total': data['total'] ?? 1,
          'percentage': data['percentage'] ?? 0,
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        };
      }).toList();
    } catch (e) {
      print('Error getting recent attempts: $e');
      return [];
    }
  }

  /// Get performance trend for a specific subject
  static Future<List<double>> getSubjectPerformanceTrend(String subject) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final userEmail = user.email;
      final userUid = user.uid;

      if (userEmail == null) return [];

      QuerySnapshot snapshot;
      try {
        // For ascending order (oldest first), use descending: false
        snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userEmail)
            .where('subject', isEqualTo: subject)
            .orderBy('createdAt', descending: false) // FIXED: Use descending: false for ascending order
            .get();

        if (snapshot.docs.isEmpty) {
          snapshot = await _firestore
              .collection('quiz_results')
              .where('userUid', isEqualTo: userUid)
              .where('subject', isEqualTo: subject)
              .orderBy('createdAt', descending: false) // FIXED: Use descending: false for ascending order
              .get();
        }
      } catch (e) {
        print('Error getting subject trend: $e');
        return [];
      }

      final percentages = <double>[];
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final score = data['score']?.toDouble() ?? 0;
        final total = data['total']?.toDouble() ?? 1;

        if (total > 0) {
          final percentage = (score / total * 100).roundToDouble();
          percentages.add(percentage);
        }
      }

      return percentages;
    } catch (e) {
      print('Error getting subject trend: $e');
      return [];
    }
  }
}