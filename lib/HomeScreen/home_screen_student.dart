import 'package:flutter/material.dart';

class HomeScreenStudent extends StatefulWidget {
  final String userEmail;

  const HomeScreenStudent({Key? key, required this.userEmail}) : super(key: key);

  @override
  State<HomeScreenStudent> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreenStudent> {
  int _currentIndex = 0;

  String get username => widget.userEmail.split('@').first;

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
  }) {
    return Expanded(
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
      child: Column(
        children: [
          buildMaterialTile(
            color: Colors.orange,
            bg: const Color(0xFFFFF2E0),
            title: 'Mathematics Notes',
            subtitle: '12 chapters',
          ),
          const SizedBox(height: 12),
          buildMaterialTile(
            color: Colors.blue,
            bg: const Color(0xFFEAF3FF),
            title: 'Computer Science Notes',
            subtitle: '15 chapters',
          ),
        ],
      ),
    );
  }

  Widget buildMaterialTile({
    required Color color,
    required Color bg,
    required String title,
    required String subtitle,
  }) {
    return Container(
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
    );
  }

  // ================= WHITE CARD WRAPPER =================
  Widget buildWhiteCard({
    required String title,
    required Widget child,
    String? trailing,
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
                Text(trailing,
                    style: const TextStyle(color: Colors.blue)),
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
        onTap: (i) => setState(() => _currentIndex = i),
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
                      ),
                      const SizedBox(width: 12),
                      buildQuickAction(
                        icon: Icons.recommend,
                        title: 'AI Recommendations',
                        subtitle: 'Personalized topics',
                        color: Colors.teal,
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
