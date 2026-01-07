// profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:se_lab_project/learning_materials/student_learning_materials_page.dart';
import 'package:se_lab_project/learning_materials/models.dart';
import 'package:se_lab_project/profile/widgets/profile_header.dart';
import 'package:se_lab_project/profile/widgets/achievements_section.dart';
import 'package:se_lab_project/profile/widgets/badges_section.dart';
import 'package:se_lab_project/profile/widgets/learning_statistics.dart';
import 'package:se_lab_project/profile/widgets/progress_by_topics.dart';
import 'package:se_lab_project/profile/settings/settings_screen.dart';
import 'package:se_lab_project/profile/profile_service.dart';
import 'package:se_lab_project/analytics-dashboard/screens/analytics_screen.dart';
import 'package:se_lab_project/ai-quiz/start_quiz_screen.dart';
import 'package:se_lab_project/authentication/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser user;

  const ProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 3; // Profile is index 3 in the navigation
  late ProfileService _profileService;
  Map<String, dynamic> _userStats = {};
  List<Map<String, dynamic>> _badges = [];
  Duration _studyTime = const Duration(hours: 0);
  List<Map<String, dynamic>> _topicProgress = [];
  int _bestStreak = 0;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _profileService = ProfileService();
    _initializeBadges();
    _loadProfileData();
  }

  void _initializeBadges() {
    _badges = [
      {
        'id': 'first_quiz',
        'name': 'First Step',
        'description': 'Complete your first quiz',
        'isUnlocked': false,
      },
      {
        'id': 'quiz_master',
        'name': 'Quiz Master',
        'description': 'Complete 10 quizzes',
        'isUnlocked': false,
      },
      {
        'id': 'expert',
        'name': 'Expert',
        'description': 'Complete 25 quizzes',
        'isUnlocked': false,
      },
      {
        'id': 'perfect_score',
        'name': 'Perfect Score',
        'description': 'Get 100% on a quiz',
        'isUnlocked': false,
      },
      {
        'id': 'subject_master',
        'name': 'Subject Master',
        'description': 'Master 3 different subjects',
        'isUnlocked': false,
      },
      {
        'id': 'high_scorer',
        'name': 'High Scorer',
        'description': 'Achieve 90% average score',
        'isUnlocked': false,
      },
      {
        'id': 'consistent',
        'name': 'Consistent',
        'description': 'Complete 5 quizzes in a row',
        'isUnlocked': false,
      },
      {
        'id': 'beginner',
        'name': 'Beginner',
        'description': 'Complete level 5',
        'isUnlocked': false,
      },
    ];
  }

  // ================= NAVIGATION METHODS =================
  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Handle navigation based on index
    if (index == 0) { // Home
      Navigator.pop(context); // Go back to home (since profile was pushed)
    } else if (index == 1) { // Quiz
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StartQuizScreen(userId: widget.user.email),
        ),
      );
    } else if (index == 2) { // Analytics
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AnalyticsScreen(),
        ),
      );
    }
    // Index 3 (Profile) doesn't need navigation - stays on current screen
  }

  Future<void> _loadProfileData() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      // Load user stats first
      final stats = await _profileService.getUserStats(widget.user.email);

      // Update badges based on stats (even if Firebase fails)
      _updateBadgesFromStats(stats);

      // Try to load badges from Firebase
      try {
        final loadedBadges = await _profileService.getUserBadges(widget.user.email, stats);
        if (loadedBadges.isNotEmpty && loadedBadges[0] is Map<String, dynamic>) {
          setState(() {
            _badges = loadedBadges.cast<Map<String, dynamic>>();
          });
        }
      } catch (e) {
        // Keep the badges we already updated from stats
      }

      // Load other data
      final studyTime = await _profileService.getStudyTime(widget.user.email);
      final topicProgress = await _profileService.getTopicProgress(widget.user.email);
      final streak = await _profileService.getBestStreak(widget.user.email);

      setState(() {
        _userStats = stats;
        _studyTime = studyTime;
        _topicProgress = topicProgress is List<Map<String, dynamic>>
            ? topicProgress
            : (topicProgress as List).cast<Map<String, dynamic>>();
        _bestStreak = streak;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
        // Update badges with empty stats (all locked)
        _updateBadgesFromStats({});
      });
    }
  }

  void _updateBadgesFromStats(Map<String, dynamic> stats) {
    final quizzesCompleted = stats['quizzesCompleted'] ?? 0;
    final averageScore = stats['averageScore'] ?? 0;
    final hasPerfectScore = stats['hasPerfectScore'] ?? false;
    final subjectsMastered = stats['subjectsMastered'] ?? 0;
    final userLevel = stats['userLevel'] ?? 1;

    setState(() {
      _badges = [
        {
          'id': 'first_quiz',
          'name': 'First Step',
          'description': 'Complete your first quiz',
          'isUnlocked': quizzesCompleted >= 1,
        },
        {
          'id': 'quiz_master',
          'name': 'Quiz Master',
          'description': 'Complete 10 quizzes',
          'isUnlocked': quizzesCompleted >= 10,
        },
        {
          'id': 'expert',
          'name': 'Expert',
          'description': 'Complete 25 quizzes',
          'isUnlocked': quizzesCompleted >= 25,
        },
        {
          'id': 'perfect_score',
          'name': 'Perfect Score',
          'description': 'Get 100% on a quiz',
          'isUnlocked': hasPerfectScore,
        },
        {
          'id': 'subject_master',
          'name': 'Subject Master',
          'description': 'Master 3 different subjects',
          'isUnlocked': subjectsMastered >= 3,
        },
        {
          'id': 'high_scorer',
          'name': 'High Scorer',
          'description': 'Achieve 90% average score',
          'isUnlocked': averageScore >= 90,
        },
        {
          'id': 'consistent',
          'name': 'Consistent',
          'description': 'Complete 5 quizzes in a row',
          'isUnlocked': quizzesCompleted >= 5,
        },
        {
          'id': 'beginner',
          'name': 'Beginner',
          'description': 'Complete level 5',
          'isUnlocked': userLevel >= 5,
        },
      ];
    });
  }

  void _handleLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await FirebaseAuth.instance.signOut();

        // Navigate to LoginScreen and remove all previous routes
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false, // remove all previous routes
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlockedCount = _badges.where((b) => b['isUnlocked'] == true).length;

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4B3BFF),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home,
              weight: _currentIndex == 0 ? 700 : 400,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.quiz,
              weight: _currentIndex == 1 ? 700 : 400,
            ),
            label: 'Quiz',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.bar_chart,
              weight: _currentIndex == 2 ? 700 : 400,
            ),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.person,
              weight: _currentIndex == 3 ? 700 : 400,
            ),
            label: 'Profile',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom Header with Settings Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Empty space on left for balance
                      const SizedBox(width: 40),

                      // Title
                      const Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      // Settings Button
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsScreen(
                                currentUser: widget.user,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.settings,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Profile Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ProfileHeader(
                    userName: widget.user.fullName,
                    userEmail: widget.user.email,
                    userRole: widget.user.role,
                    userLevel: _userStats['userLevel'] ?? 1,
                    userPoints: _userStats['totalPoints'] ?? 0,
                    pointsToNextLevel: _calculatePointsToNextLevel(_userStats['totalPoints'] ?? 0),
                  ),
                ),

                const SizedBox(height: 20),

                // Main Content with Rounded Corners
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: _isLoading
                      ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4F6CFF),
                      ),
                    ),
                  )
                      : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_hasError)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning, color: Colors.orange),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Showing offline data',
                                        style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Badges: $unlockedCount/8 unlocked',
                                        style: const TextStyle(
                                          color: Colors.orange,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Achievements Section
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: AchievementsSection(
                            quizzesCompleted: _userStats['quizzesCompleted'] ?? 0,
                            totalPoints: _userStats['totalPoints'] ?? 0,
                            userLevel: _userStats['userLevel'] ?? 1,
                            badgesEarned: unlockedCount,
                          ),
                        ),

                        // Badges Section
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: BadgesSection(badges: _badges),
                        ),

                        // Learning Statistics
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: LearningStatistics(
                            studyTime: _studyTime,
                            averageScore: _userStats['averageScore'] ?? 0,
                            bestStreak: _bestStreak,
                            topicsMastered: _userStats['subjectsMastered'] ?? 0,
                          ),
                        ),

                        // Progress by Topics
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ProgressByTopics(topicProgress: _topicProgress),
                        ),

                        // Logout Button
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.logout),
                              label: const Text('Logout'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () => _handleLogout(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _calculatePointsToNextLevel(int currentPoints) {
    final currentLevel = _userStats['userLevel'] ?? 1;
    final pointsForNextLevel = currentLevel * 200;
    return (pointsForNextLevel - currentPoints).clamp(0, 200);
  }
}