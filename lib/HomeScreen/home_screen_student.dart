import 'package:flutter/material.dart';
import 'package:se_lab_project/learning_materials/student_learning_materials_page.dart';
import 'package:se_lab_project/profile/profile.dart'; // Add this import
import '../learning_materials/models.dart';

class HomeScreenStudent extends StatefulWidget {
  final String userEmail;
  final Map<String, dynamic>? studentData; // Add this

  const HomeScreenStudent({
    Key? key,
    required this.userEmail,
    this.studentData,
  }) : super(key: key);

  @override
  State<HomeScreenStudent> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreenStudent> {
  int _currentIndex = 0;

  String get username => widget.userEmail.split('@').first;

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analytics - Coming Soon!')),
      );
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
          userName: username, // from widget.userEmail.split('@').first
          userEmail: widget.userEmail,
          userRole: 'Student',
          userLevel: 12, // You can store this in state management
          userPoints: 2450, // You can store this in state management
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
              const Text(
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
                style:
                const TextStyle(color: Colors.white70, fontSize: 12)),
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
                  style:
                  const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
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
                    style:
                    const TextStyle(fontWeight: FontWeight.bold)),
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
                  style:
                  const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              SizedBox(
                width: 80,
                child: LinearProgressIndicator(
                  value: score / 10,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation(
                      Color(0xFF6A5ACD)),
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
      child: Column(
        children: [
          buildMaterialTile(
            color: Colors.orange,
            bg: const Color(0xFFFFF2E0),
            title: 'Mathematics Notes',
            subtitle: '12 chapters',
            onTap: _navigateToLearningMaterials,
          ),
          const SizedBox(height: 12),
          buildMaterialTile(
            color: Colors.blue,
            bg: const Color(0xFFEAF3FF),
            title: 'Computer Science Notes',
            subtitle: '15 chapters',
            onTap: _navigateToLearningMaterials,
          ),
        ],
      ),
    );
  }

  void _navigateToLearningMaterials() {
    // Sample data for student learning materials
    List<LearningMaterial> studentMaterials = [
      LearningMaterial(
        id: '1',
        title: 'Calculus Fundamentals',
        category: 'Mathematics',
        type: 'PDF',
        size: '2.4 MB',
        chapters: 8,
        uploadDate: '2024-01-15',
        downloads: 234,
        uploadedBy: 'Dr. Sarah Wong',
      ),
      LearningMaterial(
        id: '2',
        title: 'Introduction to Programming',
        category: 'Computer Science',
        type: 'PDF',
        size: '3.1 MB',
        chapters: 12,
        uploadDate: '2024-01-10',
        downloads: 189,
        uploadedBy: 'Dr. Sarah Wong',
      ),
      LearningMaterial(
        id: '3',
        title: 'Physics Basics',
        category: 'Physics',
        type: 'PDF',
        size: '4.2 MB',
        chapters: 6,
        uploadDate: '2024-01-05',
        downloads: 156,
        uploadedBy: 'Dr. Sarah Wong',
      ),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LearningMaterialsPage(
          materials: studentMaterials,
          user: User(
            name: username,
            email: widget.userEmail,
            role: 'Student',
          ),
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Widget buildMaterialTile({
    required Color color,
    required Color bg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration:
        BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration:
              BoxDecoration(color: color, shape: BoxShape.circle),
              child: const Icon(Icons.menu_book, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                    const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style:
                    const TextStyle(color: Colors.black54)),
              ],
            ),
          ],
        ),
      ),
    );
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
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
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

  // ================= MAIN BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped, // Updated to use new method
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4B3BFF),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quiz'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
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

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Quick Actions',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),

                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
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
                        icon: Icons.recommend,
                        title: 'AI Recommendations',
                        subtitle: 'Personalized topics',
                        color: Colors.teal,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('AI Recommendations - Coming Soon!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),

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