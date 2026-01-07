import 'package:flutter/material.dart';
import 'package:se_lab_project/learning_materials/models.dart';
import 'package:se_lab_project/learning_materials/monitor_students.dart';
import 'package:se_lab_project/profile/lecturer_profile_screen.dart';
import 'package:se_lab_project/ai-quiz/question_bank_screen.dart';
import 'package:se_lab_project/notification-module/lecturer_notification_screen.dart';

class LecturerDashboard extends StatelessWidget {
  final AppUser user;
  final Function(String) onNavigate;
  final VoidCallback onLogout;

  const LecturerDashboard({
    super.key,
    required this.user,
    required this.onNavigate,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFFD02878)],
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
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: TextStyle(
                                color: Colors.white.withAlpha(255),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              user.department ?? 'Lecturer',
                              style: TextStyle(
                                color: Colors.white.withAlpha(230),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => _navigateToProfile(context),
                          child: Container(
                            width: 60,
                            height: 60,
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
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(51),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.person, color: Colors.white, size: 28),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _navigateToMonitorStudents(context),
                            child: _buildStatCard(
                              icon: Icons.people,
                              label: 'Students',
                              value: user.studentsCount.toString(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => onNavigate('learning-materials'),
                            child: _buildStatCard(
                              icon: Icons.description,
                              label: 'Materials',
                              value: user.materialsCount.toString(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _navigateToQuestionBank(context),
                            child: _buildStatCard(
                              icon: Icons.quiz,
                              label: 'Questions',
                              value: user.questionsCount.toString(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Quick Actions
                    Column(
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
                              icon: Icons.cloud_upload,
                              title: 'Upload Materials',
                              subtitle: 'Add study resources',
                              gradient: const LinearGradient(
                                colors: [Color(0xFF006494), Color(0xFF0083B0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () => onNavigate('learning-materials'),
                            ),
                            _buildActionCard(
                              icon: Icons.quiz,
                              title: 'Question Bank',
                              subtitle: 'Manage quiz questions',
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4B0082), Color(0xFF7600BC)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () => _navigateToQuestionBank(context),
                            ),
                            _buildActionCard(
                              icon: Icons.analytics,
                              title: 'Monitor Students',
                              subtitle: 'View performance',
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F9D58), Color(0xFF137D4A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () => _navigateToMonitorStudents(context),
                            ),
                            _buildActionCard(
                              icon: Icons.notifications,
                              title: 'Send Notifications',
                              subtitle: 'Engage students',
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD97706), Color(0xFFB45309)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LecturerNotificationScreen(
                                      lecturerId: user.uid,
                                      lecturerName: user.fullName,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Recent Activity
                    Container(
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
                            'Recent Activity',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Column(
                            children: [
                              _buildActivityItem(
                                icon: Icons.cloud_upload,
                                title: 'Material Uploaded',
                                subtitle: 'Classical Mechanics - Physics',
                                time: '2h ago',
                                color: const Color(0xFF0096C7),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => _navigateToQuestionBank(context),
                                child: _buildActivityItem(
                                  icon: Icons.quiz,
                                  title: 'Questions Added',
                                  subtitle: '5 new questions to Mathematics',
                                  time: '5h ago',
                                  color: const Color(0xFF7600BC),
                                ),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => _navigateToMonitorStudents(context),
                                child: _buildActivityItem(
                                  icon: Icons.people,
                                  title: 'Student Progress',
                                  subtitle: '12 students completed quizzes today',
                                  time: '1d ago',
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Class Performance Overview
                    Container(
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
                            'Class Performance Overview',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 1.3,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            children: [
                              _buildPerformanceCard(
                                title: 'Average Score',
                                value: '78%',
                                subtitle: '↑ 5% from last week',
                                bgColor: const Color(0xFFE6F4EA),
                                valueColor: const Color(0xFF16A34A),
                              ),
                              GestureDetector(
                                onTap: () => _navigateToMonitorStudents(context),
                                child: _buildPerformanceCard(
                                  title: 'Active Students',
                                  value: '12/15',
                                  subtitle: '80% engagement',
                                  bgColor: const Color(0xFFE6F0FA),
                                  valueColor: const Color(0xFF3B82F6),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _navigateToQuestionBank(context),
                                child: _buildPerformanceCard(
                                  title: 'Quizzes Taken',
                                  value: '89',
                                  subtitle: 'This week',
                                  bgColor: const Color(0xFFF0E6FA),
                                  valueColor: const Color(0xFF8B5CF6),
                                ),
                              ),
                              _buildPerformanceCard(
                                title: 'Material Downloads',
                                value: '234',
                                subtitle: 'Total this month',
                                bgColor: const Color(0xFFFFF4E6),
                                valueColor: const Color(0xFFEA580C),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Weak Topics Alert
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFEE2E2), Color(0xFFFED7AA)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                            child: const Icon(Icons.message, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Attention Needed',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Students are struggling with Physics - Quantum Mechanics and Chemistry - Organic Reactions',
                                  style: TextStyle(color: Color(0xFF666666)),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => _navigateToMonitorStudents(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEF4444),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Review Student Performance'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  // ================= Navigation Methods =================
  void _navigateToMonitorStudents(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MonitorStudentsPage(
          lecturerId: user.uid,
        ),
      ),
    );
  }

  void _navigateToQuestionBank(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionBankScreen(
          user: user,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LecturerProfileScreen(
          user: user,
          onLogout: onLogout,
        ),
      ),
    );
  }

  // ================= Widgets =================
  Widget _buildStatCard({required IconData icon, required String label, required String value}) {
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
    required VoidCallback onTap,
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: Color(0xFF666666))),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: Color(0xFF999999))),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard({
    required String title,
    required String value,
    required String subtitle,
    required Color bgColor,
    required Color valueColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(color: valueColor, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF666666), fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 10, spreadRadius: 2),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.analytics,
            label: 'Home',
            isActive: true,
            onTap: () {},
          ),
          _buildNavItem(
            icon: Icons.cloud_upload,
            label: 'Upload',
            onTap: () => onNavigate('learning-materials'),
          ),
          _buildNavItem(
            icon: Icons.people,
            label: 'Students',
            onTap: () => _navigateToMonitorStudents(context),
          ),
          _buildNavItem(
            icon: Icons.person,
            label: 'Profile',
            onTap: () => _navigateToProfile(context),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFF5F3FF) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isActive ? const Color(0xFF7C3AED) : const Color(0xFF999999), size: 20),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isActive ? const Color(0xFF7C3AED) : const Color(0xFF666666), fontSize: 12)),
        ],
      ),
    );
  }
}
