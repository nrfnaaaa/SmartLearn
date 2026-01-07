// profile/profile_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats(String userEmail) async {
    try {
      // Get quiz results count
      final quizResultsSnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userEmail)
          .get();

      final quizResults = quizResultsSnapshot.docs;

      // Calculate statistics - FIXED: Use percentage field like home screen
      int quizzesCompleted = quizResults.length;
      double totalPercentage = 0.0;
      double averageScore = 0.0;
      Set<String> subjectsSet = <String>{};
      Map<String, List<double>> subjectScores = {};
      int perfectScores = 0;
      bool hasPerfectScore = false;

      for (var doc in quizResults) {
        final data = doc.data();
        // FIX: Use percentage field instead of calculating from score/total
        final percentage = (data['percentage'] ?? 0).toDouble();
        final subject = data['subject']?.toString() ?? 'Unknown';

        totalPercentage += percentage;
        subjectsSet.add(subject);

        if (!subjectScores.containsKey(subject)) {
          subjectScores[subject] = [];
        }
        subjectScores[subject]!.add(percentage);

        // Check for perfect scores
        if (percentage == 100) {
          perfectScores++;
          hasPerfectScore = true;
        }
      }

      // FIX: Calculate average percentage correctly
      averageScore = quizzesCompleted > 0 ? totalPercentage / quizzesCompleted : 0.0;

      // Calculate points - also fix this to be consistent
      // Points should be based on average score and quiz count
      int totalPoints = (averageScore * 2).round() + (quizzesCompleted * 10);
      int userLevel = _calculateLevel(totalPoints);

      // Calculate subjects mastered (average >= 80 and at least 2 quizzes)
      int subjectsMastered = 0;
      for (var entry in subjectScores.entries) {
        final scores = entry.value;
        final avg = scores.reduce((a, b) => a + b) / scores.length;
        if (avg >= 80 && scores.length >= 2) {
          subjectsMastered++;
        }
      }

      return {
        'quizzesCompleted': quizzesCompleted,
        'totalPoints': totalPoints,
        'userLevel': userLevel,
        'averageScore': averageScore.round(),
        'subjectsMastered': subjectsMastered,
        'perfectScores': perfectScores,
        'hasPerfectScore': hasPerfectScore,
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {
        'quizzesCompleted': 0,
        'totalPoints': 0,
        'userLevel': 1,
        'averageScore': 0,
        'subjectsMastered': 0,
        'perfectScores': 0,
        'hasPerfectScore': false,
      };
    }
  }

  int _calculateLevel(int points) {
    // More gradual leveling: level 1 = 0-99, level 2 = 100-199, etc.
    return (points / 100).floor() + 1;
  }

  // Get badges/achievements based on user stats
  Future<List<Map<String, dynamic>>> getUserBadges(String userEmail, Map<String, dynamic> userStats) async {
    try {
      final List<Map<String, dynamic>> allBadges = [
        {
          'id': 'first_quiz',
          'name': 'First Step',
          'description': 'Complete your first quiz',
          'icon': Icons.play_arrow.codePoint,
          'color': 'blue',
          'condition': (stats) => stats['quizzesCompleted'] >= 1,
        },
        {
          'id': 'quiz_master',
          'name': 'Quiz Master',
          'description': 'Complete 10 quizzes',
          'icon': Icons.quiz.codePoint,
          'color': 'purple',
          'condition': (stats) => stats['quizzesCompleted'] >= 10,
        },
        {
          'id': 'expert',
          'name': 'Expert',
          'description': 'Complete 25 quizzes',
          'icon': Icons.school.codePoint,
          'color': 'orange',
          'condition': (stats) => stats['quizzesCompleted'] >= 25,
        },
        {
          'id': 'perfect_score',
          'name': 'Perfect Score',
          'description': 'Get 100% on a quiz',
          'icon': Icons.emoji_events.codePoint,
          'color': 'gold',
          'condition': (stats) => stats['hasPerfectScore'] == true,
        },
        {
          'id': 'subject_master',
          'name': 'Subject Master',
          'description': 'Master 3 different subjects',
          'icon': Icons.star.codePoint,
          'color': 'green',
          'condition': (stats) => stats['subjectsMastered'] >= 3,
        },
        {
          'id': 'high_scorer',
          'name': 'High Scorer',
          'description': 'Achieve 90% average score',
          'icon': Icons.trending_up.codePoint,
          'color': 'red',
          'condition': (stats) => stats['averageScore'] >= 90,
        },
        {
          'id': 'consistent',
          'name': 'Consistent',
          'description': 'Complete 5 quizzes in a row',
          'icon': Icons.timelapse.codePoint,
          'color': 'teal',
          'condition': (stats) => stats['quizzesCompleted'] >= 5,
        },
        {
          'id': 'beginner',
          'name': 'Beginner',
          'description': 'Complete level 5',
          'icon': Icons.flash_on.codePoint,
          'color': 'cyan',
          'condition': (stats) => stats['userLevel'] >= 5,
        },
      ];

      // Check which badges are unlocked
      final List<Map<String, dynamic>> userBadges = [];
      for (var badge in allBadges) {
        final condition = badge['condition'] as bool Function(Map<String, dynamic>);
        final isUnlocked = condition(userStats);

        userBadges.add({
          'id': badge['id'],
          'name': badge['name'],
          'description': badge['description'],
          'icon': badge['icon'],
          'color': badge['color'],
          'isUnlocked': isUnlocked,
        });
      }

      return userBadges;
    } catch (e) {
      print('Error getting badges: $e');
      return [];
    }
  }

  // Get study time (simulated - in real app track actual study sessions)
  Future<Duration> getStudyTime(String userEmail) async {
    try {
      // Simulate study time based on quizzes completed
      final stats = await getUserStats(userEmail);
      final quizzesCompleted = stats['quizzesCompleted'] ?? 0;

      // Assume 15 minutes per quiz on average
      final minutes = quizzesCompleted * 15;
      return Duration(minutes: minutes);
    } catch (e) {
      return const Duration(hours: 0);
    }
  }

  // Get topic progress
  Future<List<Map<String, dynamic>>> getTopicProgress(String userEmail) async {
    try {
      final quizResultsSnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userEmail)
          .get();

      final results = quizResultsSnapshot.docs;

      // Group by subject
      final Map<String, Map<String, dynamic>> subjectData = {};

      for (var doc in results) {
        final data = doc.data();
        final subject = data['subject']?.toString() ?? 'Unknown';
        final score = (data['score'] ?? 0).toDouble();
        final total = (data['total'] ?? 10).toDouble();
        final percentage = (score / total * 100).round();

        if (!subjectData.containsKey(subject)) {
          subjectData[subject] = {
            'subject': subject,
            'totalQuizzes': 0,
            'totalScore': 0,
          };
        }

        subjectData[subject]!['totalQuizzes'] = (subjectData[subject]!['totalQuizzes'] as int) + 1;
        subjectData[subject]!['totalScore'] = (subjectData[subject]!['totalScore'] as int) + percentage;
      }

      // Calculate averages
      final List<Map<String, dynamic>> topicList = [];
      subjectData.forEach((subject, data) {
        final totalScore = data['totalScore'] as int;
        final totalQuizzes = data['totalQuizzes'] as int;
        final avg = totalQuizzes > 0 ? totalScore / totalQuizzes : 0;

        topicList.add({
          'subject': subject,
          'averageScore': avg.round(),
          'quizzesCount': totalQuizzes,
          'progress': avg / 100,
        });
      });

      // Sort by average score
      topicList.sort((a, b) => (b['averageScore'] as int).compareTo(a['averageScore'] as int));

      return topicList;
    } catch (e) {
      print('Error getting topic progress: $e');
      return [];
    }
  }

  // Calculate best streak (simulated for now)
  Future<int> getBestStreak(String userEmail) async {
    try {
      // In a real app, you'd track daily quiz completions
      // For now, simulate based on quiz completion
      final stats = await getUserStats(userEmail);
      final quizzesCompleted = stats['quizzesCompleted'] ?? 0;

      if (quizzesCompleted >= 20) return 7;
      if (quizzesCompleted >= 10) return 5;
      if (quizzesCompleted >= 5) return 3;
      if (quizzesCompleted >= 1) return 1;
      return 0;
    } catch (e) {
      return 0;
    }
  }
}