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

  // User stats
  int _userLevel = 1;
  int _userPoints = 0;
  int _userBadges = 0;

  @override
  void initState() {
    super.initState();
    _setupFCM();
    _loadUserStats();
  }

  Future<void> _setupFCM() async {
    // Check if NotificationService actually has this method
    // If not, you might need to initialize notifications differently
    // await _notificationService.initNotifications(widget.user.uid); // Remove or fix this line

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
  }

  Future<void> _loadUserStats() async {
    try {
      final doc = await _firestore.collection('users').doc(widget.user.email).get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _userLevel = data['level'] ?? 1;
          _userPoints = data['totalPoints'] ?? 0;
          _userBadges = (data['badgesEarned'] as int?) ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Error loading user stats: $e');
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
      );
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
    );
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
            recommendation: recommendation,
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

  // Stream to get user's quiz results
  Stream<List<Map<String, dynamic>>> get _quizResultsStream {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('quiz_results')
        .where('userId', isEqualTo: user.email)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'subject': data['subject'] ?? 'Unknown',
        'difficulty': data['difficulty'] ?? 'Medium',
        'score': data['score'] ?? 0,
        'total': data['total'] ?? 10,
        'percentage': data['percentage'] ?? 0,
        'createdAt':
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      };
    }).toList());
  }

  // Overall average score
  Stream<double> get _overallAverageScoreStream {
    return _quizResultsStream.map((results) {
      if (results.isEmpty) return 0.0;
      final totalPercentage =
      results.fold(0.0, (sum, result) => sum + (result['percentage'] ?? 0));
      return totalPercentage / results.length;
    });
  }

  // Total quizzes taken
  Stream<int> get _quizzesTakenStream {
    return _quizResultsStream.map((results) => results.length);
  }

  // Subject-wise performance
  Stream<List<Map<String, dynamic>>> get _subjectWisePerformanceStream {
    return _quizResultsStream.map((results) {
      if (results.isEmpty) return [];

      final Map<String, List<double>> subjectData = {};

      for (var result in results) {
        final subject = result['subject'] ?? 'Unknown';
        final percentage = (result['percentage'] ?? 0).toDouble();
        subjectData.putIfAbsent(subject, () => []).add(percentage);
      }

      final List<Map<String, dynamic>> subjectList = [];
      subjectData.forEach((subject, percentages) {
        final average = percentages.reduce((a, b) => a + b) / percentages.length;
        final quizCount = percentages.length;
        subjectList.add({
          'subject': subject,
          'average': average,
          'quizCount': quizCount,
        });
      });

      subjectList.sort((a, b) => (b['average'] as double)
          .compareTo(a['average'] as double));

      return subjectList;
    });
  }

  // Best subject
  Stream<Map<String, dynamic>> get _bestSubjectStream {
    return _subjectWisePerformanceStream.map((subjectList) {
      if (subjectList.isEmpty) return {'subject': 'None', 'score': 0};
      final bestSubject = subjectList.first;
      return {
        'subject': bestSubject['subject'] ?? 'Unknown',
        'score': (bestSubject['average'] as double).round()
      };
    });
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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StartQuizScreen(userId: userEmail),
                      ),
                    );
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
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _quizResultsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Row(
                  children: [
                    Expanded(child: _buildLoadingStat()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildLoadingStat()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildLoadingStat()),
                  ],
                );
              }

              return Row(
                children: [
                  // Overall Average Score
                  StreamBuilder<double>(
                    stream: _overallAverageScoreStream,
                    builder: (context, avgSnapshot) {
                      final avgScore = avgSnapshot.data ?? 0.0;
                      return _buildPerformanceStat(
                        title: 'Overall Average',
                        value: '${avgScore.round()}%',
                        bg: const Color(0xFFE9FFF1),
                        color: avgScore >= 70
                            ? Colors.green
                            : avgScore >= 50
                            ? Colors.orange
                            : Colors.red,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  // Quizzes Taken
                  StreamBuilder<int>(
                    stream: _quizzesTakenStream,
                    builder: (context, countSnapshot) {
                      final quizzesTaken = countSnapshot.data ?? 0;
                      return _buildPerformanceStat(
                        title: 'Quizzes Taken',
                        value: '$quizzesTaken',
                        bg: const Color(0xFFEAF3FF),
                        color: quizzesTaken >= 5
                            ? Colors.blue
                            : quizzesTaken >= 2
                            ? Colors.blue.shade600
                            : Colors.blue.shade400,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  // Best Subject
                  StreamBuilder<Map<String, dynamic>>(
                    stream: _bestSubjectStream,
                    builder: (context, bestSnapshot) {
                      final bestSubject =
                          bestSnapshot.data ?? {'subject': 'None', 'score': 0};
                      return _buildPerformanceStat(
                        title: 'Best Subject',
                        value: bestSubject['subject']?.toString() ?? 'None',
                        bg: const Color(0xFFFFF2E0),
                        color: Colors.orange,
                      );
                    },
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          // Subject-wise Performance
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _subjectWisePerformanceStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Column(
                  children: [
                    _buildLoadingSubjectRow(),
                    const SizedBox(height: 8),
                    _buildLoadingSubjectRow(),
                    const SizedBox(height: 8),
                    _buildLoadingSubjectRow(),
                  ],
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    'Error loading subject data',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              }

              final subjectList = snapshot.data ?? [];

              if (subjectList.isEmpty) {
                return Column(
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
                );
              }

              return Column(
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
                  ...subjectList.map((subjectData) => _buildSubjectRow(
                    subject: subjectData['subject']?.toString() ?? 'Unknown',
                    percentage: (subjectData['average'] as double?) ?? 0.0,
                    quizCount: (subjectData['quizCount'] as int?) ?? 0,
                  )),
                ],
              );
            },
          ),
        ],
      ),
    );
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

                  // Stats Cards (Level, Points, Badges) - Now dynamic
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
                          value: '$_userBadges',
                          color: Colors.cyanAccent,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Actions Section
                  _buildQuickActionsSection(),

                  const SizedBox(height: 24),

                  // Performance Overview (dynamic)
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
  final VoidCallback? onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}