import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/learning_materials/student_learning_materials_page.dart';
import 'package:se_lab_project/profile/profile.dart';
import '../learning_materials/models.dart';
import '../services/material_service.dart';
import 'package:se_lab_project/analytics-dashboard/screens/analytics_screen.dart'; // ADDED: Analytics import

class HomeScreenStudent extends StatefulWidget {
  final AppUser user;

  const HomeScreenStudent({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<HomeScreenStudent> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreenStudent> {
  int _currentIndex = 0;
  final MaterialService _materialService = MaterialService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get username => widget.user.fullName;

  // ================= NAVIGATION METHODS =================
  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Handle navigation based on index
    if (index == 1) { // Quiz
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz - Coming Soon!')),
      );
    } else if (index == 2) { // Analytics
      _navigateToAnalytics(); // UPDATED: Call analytics navigation
    } else if (index == 3) { // Profile
      _navigateToProfile();
    }
    // Index 0 (Home) doesn't need navigation - stays on current screen
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          user: widget.user,
          userLevel: 12,
          userPoints: 2450,
        ),
      ),
    );
  }

  // ADDED: Navigate to AnalyticsScreen
  void _navigateToAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AnalyticsScreen(),
      ),
    );
  }

  // Stream to get all learning materials (for students)
  Stream<List<LearningMaterial>> get _allMaterialsStream {
    return _firestore
        .collection('learning_materials')
        .orderBy('uploadDate', descending: true)
        .limit(10) // Limit to 10 most recent materials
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

  // Get popular materials (most downloads)
  Stream<List<LearningMaterial>> get _popularMaterialsStream {
    return _firestore
        .collection('learning_materials')
        .orderBy('downloads', descending: true)
        .limit(5) // Top 5 most downloaded
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
        .toList());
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

  // ================= HEADER =================
  Widget buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                username,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.user.department ?? 'Student',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
          ClipOval(
            child: Image.asset(
              'assets/images/brainybytes.png',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  // ================= STAT CARDS =================
  Widget buildStatCard({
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

  // ================= QUICK ACTION =================
  Widget buildQuickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  // ================= QUICK ACTIONS SECTION =================
  Widget buildQuickActionsSection() {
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
              buildQuickAction(
                icon: Icons.quiz,
                title: 'Start Quiz',
                subtitle: 'Test your knowledge',
                color: Colors.deepPurple,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Quiz - Coming Soon!')),
                  );
                },
              ),
              const SizedBox(width: 12),
              buildQuickAction(
                icon: Icons.bar_chart,
                title: 'Analytics',
                subtitle: 'View performance',
                color: Colors.pink,
                onTap: _navigateToAnalytics,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              buildQuickAction(
                icon: Icons.recommend,
                title: 'AI Recommendations',
                subtitle: 'Personalized topics',
                color: Colors.teal,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('AI Recommendations - Coming Soon!')),
                  );
                },
              ),
              const SizedBox(width: 12),
              buildQuickAction(
                icon: Icons.menu_book,
                title: 'Materials',
                subtitle: 'Study resources',
                color: Colors.amber,
                onTap: _navigateToLearningMaterials,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= PERFORMANCE OVERVIEW =================
  Widget buildPerformanceOverview() {
    return buildWhiteCard(
      title: 'Performance Overview',
      child: Column(
        children: [
          Row(
            children: [
              buildPerformanceStat(
                title: 'Average Score',
                value: '73%',
                bg: const Color(0xFFE9FFF1),
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              buildPerformanceStat(
                title: 'Quizzes Taken',
                value: '3',
                bg: const Color(0xFFEAF3FF),
                color: Colors.blue,
              ),
            ],
          ),
          const SizedBox(height: 16),
          buildQuizRow('Physics', 'Hard', '2025-11-27', 5),
          buildQuizRow('Mathematics', 'Hard', '2025-11-28', 7),
          buildQuizRow('Computer Science', 'Medium', '2025-11-29', 10),
        ],
      ),
    );
  }

  Widget buildPerformanceStat({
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
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
      ),
    );
  }

  Widget buildQuizRow(
      String subject, String difficulty, String date, int score) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('$difficulty • $date',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$score/10',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              SizedBox(
                width: 80,
                child: LinearProgressIndicator(
                  value: score / 10,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF6A5ACD)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= LEARNING MATERIALS =================
  Widget buildLearningMaterials() {
    return buildWhiteCard(
      title: 'Learning Materials',
      trailing: 'View All',
      onTrailingTap: _navigateToLearningMaterials,
      child: StreamBuilder<List<LearningMaterial>>(
        stream: _popularMaterialsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Text('Error loading materials');
          }

          final materials = snapshot.data ?? [];

          if (materials.isEmpty) {
            return Column(
              children: [
                Icon(Icons.folder_open, size: 60, color: Colors.grey[400]),
                SizedBox(height: 12),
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
                buildMaterialTile(
                  material: topMaterials[0],
                  onTap: _navigateToLearningMaterials,
                ),
              if (topMaterials.length >= 2) SizedBox(height: 12),
              if (topMaterials.length >= 2)
                buildMaterialTile(
                  material: topMaterials[1],
                  onTap: _navigateToLearningMaterials,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget buildMaterialTile({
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
      'Mathematics': Color(0xFFFFF2E0),
      'Computer Science': Color(0xFFEAF3FF),
      'Physics': Color(0xFFFFE5E5),
      'Chemistry': Color(0xFFE6F7E9),
      'Biology': Color(0xFFF3E6FF),
      'English': Color(0xFFE6F7F7),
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
              decoration:
              BoxDecoration(color: color, shape: BoxShape.circle),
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
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          material.category,
                          style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('${material.chapters} chapters',
                          style: const TextStyle(color: Colors.black54)),
                      SizedBox(width: 8),
                      Text(material.size,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.download, size: 12, color: Colors.grey[600]),
                      SizedBox(width: 4),
                      Text('${material.downloads} downloads',
                          style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                      SizedBox(width: 12),
                      Icon(Icons.person, size: 12, color: Colors.grey[600]),
                      SizedBox(width: 4),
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

  // ================= WHITE CARD WRAPPER =================
  Widget buildWhiteCard({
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

  // ================= MATERIALS COUNT BADGE =================
  Widget buildMaterialsCountBadge() {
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
              SizedBox(width: 4),
              Text(
                '$count materials',
                style: TextStyle(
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

  // ================= MAIN BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4B3BFF),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quiz'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4B3BFF), Color(0xFF6A5ACD)],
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
                buildHeaderSection(),

                // Materials count badge
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: buildMaterialsCountBadge(),
                ),

                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      buildStatCard(
                        icon: Icons.bolt,
                        label: 'Level',
                        value: '12',
                        color: Colors.yellowAccent,
                      ),
                      buildStatCard(
                        icon: Icons.emoji_events,
                        label: 'Points',
                        value: '2450',
                        color: Colors.orangeAccent,
                      ),
                      buildStatCard(
                        icon: Icons.workspace_premium,
                        label: 'Badges',
                        value: '4',
                        color: Colors.cyanAccent,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Quick Actions Section
                buildQuickActionsSection(),

                const SizedBox(height: 24),

                buildPerformanceOverview(),
                buildLearningMaterials(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}