import 'package:flutter/material.dart';
import 'package:se_lab_project/profile/settings/settings_screen.dart';
import 'package:se_lab_project/authentication/login_screen.dart';

class LecturerProfileScreen extends StatelessWidget {
  const LecturerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔒 STATIC DATA (NO FIRESTORE)
    const String name = 'Dr. John Doe';
    const String email = 'lecturer@university.edu';
    const String department = 'Computer Science';
    const String joinDate = 'November 2025';

    const int materialsCount = 12;
    const int questionsCount = 48;
    const int studentsCount = 120;
    const int totalDownloads = 1340;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(
              name,
              email,
              department,
              joinDate,
            ),
            const SizedBox(height: 24),
            _buildAccountInfo(
              email,
              department,
              joinDate,
            ),
            const SizedBox(height: 24),
            _buildTeachingStats(
              materialsCount,
              questionsCount,
              studentsCount,
              totalDownloads,
            ),
            const SizedBox(height: 24),
            _buildLogoutButton(context),
          ],
        ),
      ),
    );
  }

  // ================= UI SECTIONS =================

  Widget _buildProfileHeader(
      String name,
      String email,
      String department,
      String joinDate,
      ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF9333EA)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Text(
                  name[0],
                  style: const TextStyle(
                    fontSize: 26,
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
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      email,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    _roleChip(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.school, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(department, style: const TextStyle(color: Colors.white)),
              const Spacer(),
              const Icon(Icons.calendar_month, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(
                'Joined $joinDate',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roleChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Lecturer',
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildAccountInfo(String email, String department, String joinDate) {
    return _card(
      title: 'Account Information',
      children: [
        _infoRow('Role', 'Lecturer'),
        _divider(),
        _infoRow('Email', email),
        _divider(),
        _infoRow('Department', department),
        _divider(),
        _infoRow('Member Since', joinDate),
      ],
    );
  }

  Widget _buildTeachingStats(
      int materials,
      int questions,
      int students,
      int downloads,
      ) {
    return _card(
      title: 'Teaching Statistics',
      children: [
        _infoRow('Materials Uploaded', materials.toString()),
        _divider(),
        _infoRow('Questions Created', questions.toString()),
        _divider(),
        _infoRow('Students Taught', students.toString()),
        _divider(),
        _infoRow('Total Downloads', downloads.toString()),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        padding: const EdgeInsets.all(16),
      ),
      onPressed: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(onLoginSuccess: (_, __) {}),
          ),
              (route) => false,
        );
      },
    );
  }

  // ================= HELPERS =================

  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _divider() => const Divider(height: 20);
}
