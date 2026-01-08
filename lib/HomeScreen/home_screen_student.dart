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

  int _userLevel = 1;
  int _userPoints = 0;
  int _userBadges = 0;

  int _quizzesTaken = 0;
  double _overallAverage = 0.0;
  Map<String, double> _subjectPerformance = {};
  Map<String, int> _subjectQuizCounts = {};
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
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        _fcmToken = token;
        await _firestore
            .collection('students')
            .doc(widget.user.uid)
            .update({'fcm_token': token});
        debugPrint("FCM token saved for student: $token");
      }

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
      final quizResultsSnapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: widget.user.email)
          .get();

      final quizResults = quizResultsSnapshot.docs;

      int quizzesCompleted = quizResults.length;
      double totalPercentage = 0.0;
      double averageScore = 0.0;
      Set<String> subjectsSet = <String>{};
      Map<String, List<double>> subjectScores = {};
      int perfectScores = 0;
      bool hasPerfectScore = false;

      for (var doc in quizResults) {
        final data = doc.data();
        final percentage = (data['percentage'] ?? 0).toDouble();
        final subject = data['subject']?.toString() ?? 'Unknown';

        totalPercentage += percentage;
        subjectsSet.add(subject);

        if (!subjectScores.containsKey(subject)) {
          subjectScores[subject] = [];
        }
        subjectScores[subject]!.add(percentage);

        if (percentage == 100) {
          perfectScores++;
          hasPerfectScore = true;
        }
      }

      averageScore = quizzesCompleted > 0 ? totalPercentage / quizzesCompleted : 0.0;
      int totalPoints = (averageScore * 2).round() + (quizzesCompleted * 10);
      int userLevel = (totalPoints / 100).floor() + 1;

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

      int badgesEarned = 0;
      if (quizzesCompleted >= 1) badgesEarned++;
      if (quizzesCompleted >= 10) badgesEarned++;
      if (quizzesCompleted >= 25) badgesEarned++;
      if (hasPerfectScore) badgesEarned++;
      if (subjectsMastered >= 3) badgesEarned++;
      if (averageScore >= 90) badgesEarned++;
      if (quizzesCompleted >= 5) badgesEarned++;
      if (userLevel >= 5) badgesEarned++;

      setState(() {
        _userLevel = userLevel;
        _userPoints = totalPoints;
        _userBadges = badgesEarned;
      });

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

    } catch (e) {
      debugPrint('Error loading user stats: $e');
      try {
        final doc = await _firestore.collection('users').doc(widget.user.email).get();
        if (doc.exists) {
          final data = doc.data()!;
          setState(() {
            _userLevel = data['userLevel'] ?? data['level'] ?? 1;
            _userPoints = data['totalPoints'] ?? 0;
            _userBadges = (data['badgesEarned'] as int?) ?? 0;
          });
        }
      } catch (fallbackError) {
        debugPrint('Fallback error: $fallbackError');
      }
    }
  }

  Future<void> _loadAnalyticsData() async {
    setState(() => _loadingAnalytics = true);
    try {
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
          _subjectQuizCounts = {};
          _strongSubjects = [];
          _weakSubjects = [];
          _loadingAnalytics = false;
        });
        return;
      }

      List<Map<String, dynamic>> attempts = [];
      Map<String, List<double>> subjectScores = {};
      Map<String, int> subjectQuizCounts = {};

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

        if (!subjectScores.containsKey(topic)) {
          subjectScores[topic] = [];
          subjectQuizCounts[topic] = 0;
        }
        subjectScores[topic]!.add(percentage);
        subjectQuizCounts[topic] = (subjectQuizCounts[topic] ?? 0) + 1;
      }

      final totalQuizzes = attempts.length;
      double totalPercentage = 0.0;
      for (var attempt in attempts) {
        totalPercentage += attempt['percentage'] as double;
      }
      final avgScore = totalQuizzes > 0 ? totalPercentage / totalQuizzes : 0.0;

      Map<String, double> topicPerformance = {};
      for (var entry in subjectScores.entries) {
        final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
        topicPerformance[entry.key] = double.parse(avg.toStringAsFixed(1));
      }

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
        _subjectQuizCounts = subjectQuizCounts;
        _strongSubjects = strongTopics;
        _weakSubjects = weakTopics;
        _loadingAnalytics = false;
      });

    } catch (e) {
      debugPrint('Error loading analytics: $e');
      setState(() => _loadingAnalytics = false);
    }
  }

  String get username => widget.user.fullName;
  String get userEmail => widget.user.email;
  String get userId => widget.user.email.split('@').first;

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StartQuizScreen(userId: userEmail),
        ),
      ).then((_) {
        _loadUserStats();
        _loadAnalyticsData();
      });
    } else if (index == 2) {
      _navigateToAnalytics();
    } else if (index == 3) {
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

  Widget _buildHeaderSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(
                        color: Colors.white.withAlpha(255),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      widget.user.department ?? 'Student',
                      style: TextStyle(
                        color: Colors.white.withAlpha(230),
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _navigateToProfile(),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/brainybytes.png',
                          fit: BoxFit.cover,
                          width: 46,
                          height: 46,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(51),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person, color: Colors.white, size: 24),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.bolt,
                  label: 'Level',
                  value: '$_userLevel',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.emoji_events,
                  label: 'Points',
                  value: '$_userPoints',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.workspace_premium,
                  label: 'Badges',
                  value: '$_userBadges/8',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withAlpha(229),
                fontSize: 10,
                height: 1.0,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback? onTap,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(76),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withAlpha(204),
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildActionCard(
                icon: Icons.quiz,
                title: 'Start Quiz',
                subtitle: 'Test your knowledge',
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F6CFF), Color(0xFF3B57E6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StartQuizScreen(userId: userEmail),
                    ),
                  ).then((_) {
                    _loadUserStats();
                    _loadAnalyticsData();
                  });
                },
              ),
              _buildActionCard(
                icon: Icons.auto_awesome,
                title: 'AI Recommendations',
                subtitle: 'Personalized topics',
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C4DFF), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: _loadingAI ? null : _startAIFlow,
              ),
              _buildActionCard(
                icon: Icons.bar_chart,
                title: 'Analytics',
                subtitle: 'View performance',
                gradient: const LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFFD02878)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: _navigateToAnalytics,
              ),
              _buildActionCard(
                icon: Icons.menu_book,
                title: 'Materials',
                subtitle: 'Study resources',
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: _navigateToLearningMaterials,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceOverview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              if (_loadingAnalytics)
                Row(
                  children: [
                    Expanded(child: _buildLoadingStat()),
                    const SizedBox(width: 8),
                    Expanded(child: _buildLoadingStat()),
                    const SizedBox(width: 8),
                    Expanded(child: _buildLoadingStat()),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _buildPerformanceStat(
                        title: 'Overall Average',
                        value: '${_overallAverage.round()}%',
                        bgColor: const Color(0xFFE6F4EA),
                        valueColor: const Color(0xFF16A34A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPerformanceStat(
                        title: 'Quizzes Taken',
                        value: '$_quizzesTaken',
                        bgColor: const Color(0xFFE6F0FA),
                        valueColor: const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPerformanceStat(
                        title: 'Strong Subject',
                        value: _strongSubjects.isNotEmpty
                            ? (_strongSubjects.first.length > 8
                            ? '${_strongSubjects.first.substring(0, 8)}...'
                            : _strongSubjects.first)
                            : 'None',
                        bgColor: const Color(0xFFF0E6FA),
                        valueColor: const Color(0xFF8B5CF6),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              if (_loadingAnalytics)
                Column(
                  children: [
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
                    Text(
                      'Subject-wise Performance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._subjectPerformance.entries.map((entry) => _buildSubjectRow(
                      subject: entry.key,
                      percentage: entry.value,
                      quizCount: _getQuizCountForSubject(entry.key),
                    )).toList(),
                    const SizedBox(height: 20),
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
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  )).toList(),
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
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  )).toList(),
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

  int _getQuizCountForSubject(String subject) {
    return _subjectQuizCounts[subject] ?? 0;
  }

  Widget _buildPerformanceStat({
    required String title,
    required String value,
    required Color bgColor,
    required Color valueColor,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(
          minHeight: 90,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(
                minHeight: 40,
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingStat() {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 90,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 14,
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
                    Flexible(
                      child: Text(
                        subject,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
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

  Widget _buildLearningMaterials() {
    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Learning Materials',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
              ),
              GestureDetector(
                onTap: _navigateToLearningMaterials,
                child: Text(
                  'View All',
                  style: const TextStyle(
                    color: Color(0xFF4F6CFF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<LearningMaterial>>(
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
        ],
      ),
    );
  }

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
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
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
                  ),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Icon(Icons.download, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('${material.downloads} downloads',
                            style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                        const SizedBox(width: 12),
                        Icon(Icons.person, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(material.uploadedBy,
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Future<void> _refreshData() async {
    await _loadUserStats();
    await _loadAnalyticsData();
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4F6CFF),
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quiz'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with gradient curved box
                _buildHeaderSection(),

                // Quick Actions Section
                _buildQuickActionsSection(),

                // Performance Overview
                _buildPerformanceOverview(),

                // Learning Materials
                _buildLearningMaterials(),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}