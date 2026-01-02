import 'package:flutter/material.dart';
import 'package:se_lab_project/profile/settings/settings_screen.dart';
import 'package:se_lab_project/learning_materials/models.dart';

class LecturerProfileScreen extends StatelessWidget {
  final AppUser user;
  final int materialsCount;
  final int questionsCount;
  final int studentsCount;
  final VoidCallback onLogout;

  const LecturerProfileScreen({
    super.key,
    required this.user,
    required this.materialsCount,
    required this.questionsCount,
    required this.studentsCount,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final String joinDate = _calculateJoinDate();
    final String department = _getUserDepartment();
    final int totalDownloads = _calculateTotalDownloads(materialsCount);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildCurvedHeader(context, department, joinDate),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildAccountInfo(user.email, department, joinDate),
                  const SizedBox(height: 24),
                  _buildTeachingStats(
                    materialsCount,
                    questionsCount,
                    studentsCount,
                    totalDownloads,
                  ),
                  const SizedBox(height: 24),
                  _buildLogoutButton(context),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _buildCurvedHeader(
      BuildContext context,
      String department,
      String joinDate,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 40,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Back + Settings
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _headerIcon(
                icon: Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
              _headerIcon(
                icon: Icons.settings,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Profile Info
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white,
                child: Text(
                  user.fullName.isNotEmpty
                      ? user.fullName[0].toUpperCase()
                      : 'L',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    _roleChip(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.school, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(department,
                  style: const TextStyle(color: Colors.white)),
              const Spacer(),
              const Icon(Icons.calendar_month,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(
                'Joined $joinDate',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerIcon({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget _roleChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        user.role,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  // ================= ACCOUNT INFO =================
  Widget _buildAccountInfo(String email, String department, String joinDate) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _infoItemBox('Role', user.role, Colors.blue.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Email', email, Colors.green.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Department', department, Colors.orange.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Member Since', joinDate, Colors.purple.shade50),
        ],
      ),
    );
  }

  Widget _infoItemBox(String label, String value, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.w600)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  // ================= TEACHING STATS 4 BOXES =================
  Widget _buildTeachingStats(
      int materials, int questions, int students, int downloads) {
    return _card(
      title: 'Teaching Statistics',
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            _statBox(
                label: 'Materials Uploaded',
                value: materials.toString(),
                gradientColors: [Colors.blue.shade200, Colors.blue.shade400],
                icon: Icons.menu_book),
            _statBox(
                label: 'Questions Created',
                value: questions.toString(),
                gradientColors: [Colors.green.shade200, Colors.green.shade400],
                icon: Icons.help_outline),
            _statBox(
                label: 'Students Taught',
                value: students.toString(),
                gradientColors: [Colors.orange.shade200, Colors.orange.shade400],
                icon: Icons.school),
            _statBox(
                label: 'Total Downloads',
                value: downloads.toString(),
                gradientColors: [Colors.purple.shade200, Colors.purple.shade400],
                icon: Icons.download),
          ],
        ),
      ],
    );
  }

  Widget _statBox(
      {required String label,
        required String value,
        required List<Color> gradientColors,
        required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: gradientColors.last.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ================= LOGOUT =================
  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onLogout,
      ),
    );
  }

  // ================= GENERIC CARD =================
  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  // ================= LOGIC =================
  String _calculateJoinDate() {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final int monthIndex = user.fullName.hashCode.abs() % 12;
    final int year = 2020 + (user.email.hashCode.abs() % 6);
    return '${months[monthIndex]} $year';
  }

  String _getUserDepartment() {
    final email = user.email.toLowerCase();
    if (email.contains('cs')) return 'Computer Science';
    if (email.contains('math')) return 'Mathematics';
    if (email.contains('phy')) return 'Physics';
    if (email.contains('chem')) return 'Chemistry';
    if (email.contains('bio')) return 'Biology';
    if (email.contains('eng')) return 'Engineering';
    if (email.contains('bus')) return 'Business Administration';
    return 'Computer Science';
  }

  int _calculateTotalDownloads(int materialsCount) {
    return (materialsCount * 100) +
        (user.fullName.hashCode.abs() % (materialsCount * 30 + 1));
  }
}
