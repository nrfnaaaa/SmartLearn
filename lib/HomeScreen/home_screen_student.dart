import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:se_lab_project/notification-module/student_notification_screen.dart';
import 'package:se_lab_project/learning_materials/student_learning_materials_page.dart';
import 'package:se_lab_project/profile/profile.dart';
import 'package:se_lab_project/learning_materials/models.dart';
import 'package:se_lab_project/services/material_service.dart';
import 'package:se_lab_project/analytics-dashboard/screens/analytics_screen.dart';
import 'package:se_lab_project/ai-quiz/ai_explanation_screen.dart';
import 'package:se_lab_project/ai-quiz/ai_recommendation_service.dart';
import 'package:se_lab_project/ai-quiz/start_quiz_screen.dart';
import '../notification-module/notification_service.dart';
import 'package:se_lab_project/main.dart';

class HomeScreenStudent extends StatefulWidget {
  final AppUser user;

  const HomeScreenStudent({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<HomeScreenStudent> createState() => _HomeScreenStudentState();
}

class _HomeScreenStudentState extends State<HomeScreenStudent> {
  int _currentIndex = 0;
  final MaterialService _materialService = MaterialService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AIRecommendationService _aiService = AIRecommendationService();
  final NotificationService _notificationService = NotificationService();

  bool _loadingAI = false;
  late String _fcmToken;

  // User stats - initialized with default values
  int _userLevel = 1;
  int _userPoints = 0;
  int _userBadges = 0;

  // Analytics data
  int _quizzesTaken = 0;
  double _overallAverage = 0.0;
  Map<String, double> _subjectPerformance = {};
  List<String> _strongSubjects = [];
  List<String> _weakSubjects = [];
  bool _loadingAnalytics = false;

  @override
  void initState() {
    super.initState();
    _setupFCM();
    _loadUserStats();
    _loadAnalyticsData();
  }

  Future<void> _setupFCM() async {
    try {
      // Get FCM token and store in Firestore
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        _fcmToken = token;
        await _firestore
            .collection('students')
            .doc(widget.user.uid)
            .update({'fcm_token': token});
        debugPrint("FCM token saved for student: $token");
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          NotificationHelper.showLocalNotification(message);
        }
      });
    } catch (e) {
      debugPrint('Error setting up FCM: $e');
    }
  }

  Future<void> _loadUserStats() async {
    try {
      // Get quiz results count - EXACTLY LIKE PROFILE SERVICE
      final quizResultsSnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: widget.user.email)
          .get();

      final quizResults = quizResultsSnapshot.docs;

      // Calculate statistics - IDENTICAL TO PROFILE SERVICE
      int quizzesCompleted = quizResults.length;
      double totalPercentage = 0.0;
      double averageScore = 0.0;
      Set<String> subjectsSet = <String>{};
      Map<String, List<double>> subjectScores = {};
      int perfectScores = 0;
      bool hasPerfectScore = false;

      for (var doc in quizResults) {
        final data = doc.data();
        // Use percentage field like profile service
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

      // Calculate average percentage - SAME AS PROFILE SERVICE
      averageScore = quizzesCompleted > 0 ? totalPercentage / quizzesCompleted : 0.0;

      // Calculate points - SAME FORMULA AS PROFILE SERVICE
      int totalPoints = (averageScore * 2).round() + (quizzesCompleted * 10);

      // Calculate user level - SAME FORMULA AS PROFILE SERVICE
      int userLevel = (totalPoints / 100).floor() + 1;

      // Calculate subjects mastered - SAME AS PROFILE SERVICE
      int subjectsMastered = 0;
      for (var entry in subjectScores.entries) {
        final scores = entry.value;
        if (scores.isNotEmpty) {
          final avg = scores.reduce((a, b) => a + b) / scores.length;
          if (avg >= 80 && scores.length >= 2) {
            subjectsMastered++;
          }
        }
      }

      // Calculate badges count - EXACTLY LIKE PROFILE SERVICE (8 badges)
      int badgesEarned = 0;

      // 1. First Step
      if (quizzesCompleted >= 1) badgesEarned++;

      // 2. Quiz Master
      if (quizzesCompleted >= 10) badgesEarned++;

      // 3. Expert
      if (quizzesCompleted >= 25) badgesEarned++;

      // 4. Perfect Score
      if (hasPerfectScore) badgesEarned++;

      // 5. Subject Master
      if (subjectsMastered >= 3) badgesEarned++;

      // 6. High Scorer
      if (averageScore >= 90) badgesEarned++;

      // 7. Consistent
      if (quizzesCompleted >= 5) badgesEarned++;

      // 8. Beginner
      if (userLevel >= 5) badgesEarned++;

      // Update state with calculated values
      setState(() {
        _userLevel = userLevel;
        _userPoints = totalPoints;
        _userBadges = badgesEarned;
      });

      // Also update Firestore to keep data consistent
      await _firestore.collection('users').doc(widget.user.email).update({
        'userLevel': userLevel,
        'level': userLevel,
        'totalPoints': totalPoints,
        'badgesEarned': badgesEarned,
        'quizzesCompleted': quizzesCompleted,
        'averageScore': averageScore.round(),
        'subjectsMastered': subjectsMastered,
        'hasPerfectScore': hasPerfectScore,
      });

      debugPrint('Home Screen Stats Calculated:');
      debugPrint('  Level: $userLevel');
      debugPrint('  Points: $totalPoints');
      debugPrint('  Badges: $badgesEarned/8');
      debugPrint('  Quizzes: $quizzesCompleted');
      debugPrint('  Avg Score: ${averageScore.round()}%');
      debugPrint('  Subjects Mastered: $subjectsMastered');

    } catch (e) {
      debugPrint('Error loading user stats: $e');

      // Fallback to stored values if calculation fails
      try {
        final doc = await _firestore.collection('users').doc(widget.user.email).get();
        if (doc.exists) {
          final data = doc.data()!;
          setState(() {
            _userLevel = data['userLevel'] ?? data['level'] ?? 1;
            _userPoints = data['totalPoints'] ?? 0;
            _userBadges = (data['badgesEarned'] as int?) ?? 0;
          });
          debugPrint('Using stored values: Level=$_userLevel, Points=$_userPoints, Badges=$_userBadges');
        }
      } catch (fallbackError) {
        debugPrint('Fallback error: $fallbackError');
      }
    }
  }

  Future<void> _loadAnalyticsData() async {
    setState(() => _loadingAnalytics = true);
    try {
      // Fetch quiz results - using the SAME query as your analytics service
      final snapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: widget.user.email)
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _quizzesTaken = 0;
          _overallAverage = 0.0;
          _subjectPerformance = {};
          _strongSubjects = [];
          _weakSubjects = [];
          _loadingAnalytics = false;
        });
        return;
      }

      // Process analytics data - SIMILAR TO ANALYTICS SERVICE
      List<Map<String, dynamic>> attempts = [];
      Map<String, List<double>> subjectScores = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final topic = data['subject']?.toString() ?? 'Unknown';
        final score = (data['score'] ?? 0).toDouble();
        final total = (data['total'] ?? 10).toDouble();
        final percentage = (score / total * 100);

        attempts.add({
          'topic': topic,
          'score': score,
          'total': total,
          'percentage': percentage,
        });

        // Track subject performance
        if (!subjectScores.containsKey(topic)) {
          subjectScores[topic] = [];
        }
        subjectScores[topic]!.add(percentage);
      }

      // Calculate overall statistics
      final totalQuizzes = attempts.length;
      double totalPercentage = 0.0;
      for (var attempt in attempts) {
        totalPercentage += attempt['percentage'] as double;
      }
      final avgScore = totalQuizzes > 0 ? totalPercentage / totalQuizzes : 0.0;

      // Calculate subject performance (average per topic)
      Map<String, double> topicPerformance = {};
      for (var entry in subjectScores.entries) {
        final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
        topicPerformance[entry.key] = double.parse(avg.toStringAsFixed(1));
      }

      // Identify strong and weak topics (top 2 and bottom 2)
      List<MapEntry<String, double>> sortedTopics = topicPerformance.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      List<String> strongTopics = sortedTopics.take(2).map((e) => e.key).toList();
      List<String> weakTopics = sortedTopics.length > 2
          ? sortedTopics.sublist(sortedTopics.length - 2).map((e) => e.key).toList()
          : [];

      setState(() {
        _quizzesTaken = totalQuizzes;
        _overallAverage = double.parse(avgScore.toStringAsFixed(1));
        _subjectPerformance = topicPerformance;
        _strongSubjects = strongTopics;
        _weakSubjects = weakTopics;
        _loadingAnalytics = false;
      });

      debugPrint('Analytics Data Loaded:');
      debugPrint('  Quizzes Taken: $_quizzesTaken');
      debugPrint('  Overall Average: $_overallAverage%');
      debugPrint('  Subjects: ${_subjectPerformance.keys.toList()}');
      debugPrint('  Strong Subjects: $_strongSubjects');
      debugPrint('  Weak Subjects: $_weakSubjects');

    } catch (e) {
      debugPrint('Error loading analytics: $e');
      setState(() => _loadingAnalytics = false);
    }
  }

  // Getters
  String get username => widget.user.fullName;
  String get userEmail => widget.user.email;
  String get userId => widget.user.email.split('@').first;

  // ================= NAVIGATION METHODS =================
  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    if (index == 1) { // Quiz
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StartQuizScreen(userId: userEmail),
        ),
      ).then((_) {
        // Reload data when returning from quiz
        _loadUserStats();
        _loadAnalyticsData();
      });
    } else if (index == 2) { // Analytics
      _navigateToAnalytics();
    } else if (index == 3) { // Profile
      _navigateToProfile();
    }
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          user: widget.user,
        ),
      ),
    ).then((_) {
      // Reload stats when returning from profile
      _loadUserStats();
      _loadAnalyticsData();
    });
  }

  void _navigateToAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AnalyticsScreen(),
      ),
    );
  }

  void _navigateToLearningMaterials() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LearningMaterialsPage(
          user: widget.user,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  /// 🔹 AI Recommendation → Explanation First
  Future<void> _startAIFlow() async {
    setState(() => _loadingAI = true);

    try {
      final recommendation = await _aiService.getRecommendation(userEmail);

      if (recommendation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No AI recommendation available')),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AIExplanationScreen(
            userId: userEmail,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loadingAI = false);
    }
  }

  // ================= MATERIALS & PERFORMANCE STREAMS =================

  // Stream to get popular materials
  Stream<List<LearningMaterial>> get _popularMaterialsStream {
    return _firestore
        .collection('learning_materials')
        .orderBy('downloads', descending: true)
        .limit(5)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
        .toList());
  }

  // Stream to get materials count
  Stream<int> get _materialsCountStream {
    return _firestore
        .collection('learning_materials')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ================= HEADER =================
  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // LEFT SIDE (existing)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back,',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
              Text(
                username,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                widget.user.department ?? 'Student',
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),

          // RIGHT SIDE (NEW)
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentNotificationScreen(studentId: widget.user.uid),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              ClipOval(
                child: Image.asset(
                  'assets/images/brainybytes.png',
                  width: 40,
                  height: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= STAT CARDS =================
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= QUICK ACTIONS =================
  // ================= QUICK ACTIONS =================
  Widget _buildQuickActionsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  title: 'Start Quiz',
                  subtitle: 'Test your knowledge',
                  icon: Icons.quiz,
                  color: const Color(0xFF4F6CFF),
                  borderColor: Colors.white,
                  borderWidth: 1.5,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StartQuizScreen(userId: userEmail),
                      ),
                    ).then((_) {
                      // Reload data when returning from quiz
                      _loadUserStats();
                      _loadAnalyticsData();
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  title: 'AI Recommendations',
                  subtitle: 'Personalized topics',
                  icon: Icons.auto_awesome,
                  color: const Color(0xFFB14DFF),
                  borderColor: Colors.white,
                  borderWidth: 1.5,
                  onTap: _loadingAI ? null : _startAIFlow,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  title: 'Analytics',
                  subtitle: 'View performance',
                  icon: Icons.bar_chart,
                  color: Colors.pink,
                  borderColor: Colors.white,
                  borderWidth: 1.5,
                  onTap: _navigateToAnalytics,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  title: 'Materials',
                  subtitle: 'Study resources',
                  icon: Icons.menu_book,
                  color: Colors.amber,
                  borderColor: Colors.white,
                  borderWidth: 1.5,
                  onTap: _navigateToLearningMaterials,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= PERFORMANCE OVERVIEW (DYNAMIC) =================
  Widget _buildPerformanceOverview() {
    return _buildWhiteCard(
      title: 'Performance Overview',
      child: Column(
        children: [
          // Stats Row
          if (_loadingAnalytics)
            Row(
              children: [
                Expanded(child: _buildLoadingStat()),
                const SizedBox(width: 12),
                Expanded(child: _buildLoadingStat()),
                const SizedBox(width: 12),
                Expanded(child: _buildLoadingStat()),
              ],
            )
          else
            Row(
              children: [
                // Overall Average Score
                _buildPerformanceStat(
                  title: 'Overall Average',
                  value: '${_overallAverage.round()}%',
                  bg: const Color(0xFFE9FFF1),
                  color: _overallAverage >= 70
                      ? Colors.green
                      : _overallAverage >= 50
                      ? Colors.orange
                      : Colors.red,
                ),
                const SizedBox(width: 12),
                // Quizzes Taken
                _buildPerformanceStat(
                  title: 'Quizzes Taken',
                  value: '$_quizzesTaken',
                  bg: const Color(0xFFEAF3FF),
                  color: _quizzesTaken >= 5
                      ? Colors.blue
                      : _quizzesTaken >= 2
                      ? Colors.blue.shade600
                      : Colors.blue.shade400,
                ),
                const SizedBox(width: 12),
                // Best Subject
                _buildPerformanceStat(
                  title: 'Strong Subject',
                  value: _strongSubjects.isNotEmpty ? _strongSubjects.first : 'None',
                  bg: const Color(0xFFFFF2E0),
                  color: Colors.orange,
                ),
              ],
            ),

          const SizedBox(height: 16),

          // Subject-wise Performance
          if (_loadingAnalytics)
            Column(
              children: [
                _buildLoadingSubjectRow(),
                const SizedBox(height: 8),
                _buildLoadingSubjectRow(),
                const SizedBox(height: 8),
                _buildLoadingSubjectRow(),
              ],
            )
          else if (_subjectPerformance.isEmpty)
            Column(
              children: [
                Icon(Icons.quiz_outlined, size: 60, color: Colors.grey[400]),
                const SizedBox(height: 12),
                const Text(
                  'No quiz attempts yet',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start your first quiz to see performance data',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Subject-wise Performance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                ..._subjectPerformance.entries.map((entry) => _buildSubjectRow(
                  subject: entry.key,
                  percentage: entry.value,
                  quizCount: _getQuizCountForSubject(entry.key),
                )),

                // Strong & Weak Subjects Summary
                if (_strongSubjects.isNotEmpty || _weakSubjects.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        'Subject Insights',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (_strongSubjects.isNotEmpty)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.green[100]!),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.arrow_upward, size: 16, color: Colors.green[700]),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Strong Areas',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.green[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ..._strongSubjects.take(2).map((subject) => Text(
                                      '• $subject',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green[700],
                                      ),
                                    )),
                                  ],
                                ),
                              ),
                            ),
                          if (_strongSubjects.isNotEmpty && _weakSubjects.isNotEmpty)
                            const SizedBox(width: 12),
                          if (_weakSubjects.isNotEmpty)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.orange[100]!),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.arrow_downward, size: 16, color: Colors.orange[700]),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Needs Practice',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.orange[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ..._weakSubjects.take(2).map((subject) => Text(
                                      '• $subject',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange[700],
                                      ),
                                    )),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Helper method to get quiz count for a subject
  int _getQuizCountForSubject(String subject) {
    // This would be more accurate if we stored this count
    // For now, estimate based on subject performance entries
    return _subjectPerformance.containsKey(subject) ? 2 : 0; // Default estimate
  }

  // ================= PERFORMANCE STAT CARD =================
  Widget _buildPerformanceStat({
    required String title,
    required String value,
    required Color bg,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration:
        BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  // ================= LOADING PLACEHOLDERS =================
  Widget _buildLoadingStat() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 12,
            color: Colors.grey[300],
            margin: const EdgeInsets.only(bottom: 8),
          ),
          Container(
            width: 40,
            height: 22,
            color: Colors.grey[200],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSubjectRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 16,
                  color: Colors.grey[300],
                  margin: const EdgeInsets.only(bottom: 8),
                ),
                Container(
                  width: 80,
                  height: 12,
                  color: Colors.grey[200],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 60,
                height: 16,
                color: Colors.grey[300],
                margin: const EdgeInsets.only(bottom: 8),
              ),
              Container(
                width: 80,
                height: 6,
                color: Colors.grey[200],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= SUBJECT ROW =================
  Widget _buildSubjectRow({
    required String subject,
    required double percentage,
    required int quizCount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: _getSubjectColor(subject),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      subject,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$quizCount ${quizCount == 1 ? 'quiz' : 'quizzes'} taken',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${percentage.round()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: percentage >= 80
                      ? Colors.green
                      : percentage >= 60
                      ? Colors.orange
                      : Colors.red,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                  valueColor: AlwaysStoppedAnimation(
                    percentage >= 80
                        ? Colors.green
                        : percentage >= 60
                        ? Colors.orange
                        : Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    final colors = {
      'Mathematics': Colors.orange,
      'Computer Science': Colors.blue,
      'Physics': Colors.red,
      'Chemistry': Colors.green,
      'Biology': Colors.purple,
      'English': Colors.teal,
      'History': Colors.brown,
      'Geography': Colors.indigo,
    };

    return colors[subject] ?? Colors.grey;
  }

  // ================= LEARNING MATERIALS =================
  Widget _buildLearningMaterials() {
    return _buildWhiteCard(
      title: 'Learning Materials',
      trailing: 'View All',
      onTrailingTap: _navigateToLearningMaterials,
      child: StreamBuilder<List<LearningMaterial>>(
        stream: _popularMaterialsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Text('Error loading materials');
          }

          final materials = snapshot.data ?? [];

          if (materials.isEmpty) {
            return Column(
              children: [
                Icon(Icons.folder_open, size: 60, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text('No learning materials available yet',
                    style: TextStyle(color: Colors.grey[600])),
              ],
            );
          }

          // Show top 2 popular materials
          final topMaterials = materials.take(2).toList();

          return Column(
            children: [
              if (topMaterials.length >= 1)
                _buildMaterialTile(
                  material: topMaterials[0],
                  onTap: _navigateToLearningMaterials,
                ),
              if (topMaterials.length >= 2) const SizedBox(height: 12),
              if (topMaterials.length >= 2)
                _buildMaterialTile(
                  material: topMaterials[1],
                  onTap: _navigateToLearningMaterials,
                ),
            ],
          );
        },
      ),
    );
  }

  // ================= INDIVIDUAL MATERIAL TILE =================
  Widget _buildMaterialTile({
    required LearningMaterial material,
    required VoidCallback onTap,
  }) {
    final categoryColors = {
      'Mathematics': Colors.orange,
      'Computer Science': Colors.blue,
      'Physics': Colors.red,
      'Chemistry': Colors.green,
      'Biology': Colors.purple,
      'English': Colors.teal,
    };

    final categoryBgColors = {
      'Mathematics': const Color(0xFFFFF2E0),
      'Computer Science': const Color(0xFFEAF3FF),
      'Physics': const Color(0xFFFFE5E5),
      'Chemistry': const Color(0xFFE6F7E9),
      'Biology': const Color(0xFFF3E6FF),
      'English': const Color(0xFFE6F7F7),
    };

    final color = categoryColors[material.category] ?? Colors.grey;
    final bgColor = categoryBgColors[material.category] ?? Colors.grey[100]!;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration:
        BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(_getFileTypeIcon(material.type), color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(material.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          material.category,
                          style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${material.chapters} chapters',
                          style: const TextStyle(color: Colors.black54)),
                      const SizedBox(width: 8),
                      Text(material.size,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.download, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text('${material.downloads} downloads',
                          style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                      const SizedBox(width: 12),
                      Icon(Icons.person, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(material.uploadedBy,
                          style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FILE TYPE ICON HELPER =================
  IconData _getFileTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PDF':
        return Icons.picture_as_pdf;
      case 'PPT':
        return Icons.slideshow;
      case 'DOCX':
        return Icons.description;
      case 'VIDEO':
        return Icons.video_library;
      case 'AUDIO':
        return Icons.audiotrack;
      default:
        return Icons.menu_book;
    }
  }

  // ================= MATERIALS COUNT BADGE =================
  Widget _buildMaterialsCountBadge() {
    return StreamBuilder<int>(
      stream: _materialsCountStream,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book, size: 14, color: Colors.purple),
              const SizedBox(width: 4),
              Text(
                '$count materials',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= WHITE CARD WRAPPER =================
  Widget _buildWhiteCard({
    required String title,
    required Widget child,
    String? trailing,
    VoidCallback? onTrailingTap,
  }) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              if (trailing != null)
                GestureDetector(
                  onTap: onTrailingTap,
                  child: Text(trailing,
                      style: const TextStyle(color: Colors.blue)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // ================= REFRESH DATA =================
  Future<void> _refreshData() async {
    await _loadUserStats();
    await _loadAnalyticsData();
    // Add a small delay to ensure UI updates
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // ================= MAIN BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4B3BFF),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quiz'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),

      // Main body
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with user info
                  _buildHeaderSection(),

                  // Materials count badge
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildMaterialsCountBadge(),
                  ),

                  const SizedBox(height: 16),

                  // Stats Cards (Level, Points, Badges) - Now dynamic and consistent
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _buildStatCard(
                          icon: Icons.bolt,
                          label: 'Level',
                          value: '$_userLevel',
                          color: Colors.yellowAccent,
                        ),
                        _buildStatCard(
                          icon: Icons.emoji_events,
                          label: 'Points',
                          value: '$_userPoints',
                          color: Colors.orangeAccent,
                        ),
                        _buildStatCard(
                          icon: Icons.workspace_premium,
                          label: 'Badges',
                          value: '$_userBadges/8',
                          color: Colors.cyanAccent,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Actions Section
                  _buildQuickActionsSection(),

                  const SizedBox(height: 24),

                  // Performance Overview (dynamic) - Now using real analytics data
                  _buildPerformanceOverview(),

                  // Learning Materials Section
                  _buildLearningMaterials(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ================= ACTION CARD COMPONENT =================
class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.borderColor = Colors.transparent,
    this.borderWidth = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}