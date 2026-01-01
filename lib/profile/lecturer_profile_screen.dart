import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:se_lab_project/profile/settings/settings_screen.dart';
import 'package:se_lab_project/authentication/login_screen.dart';

class LecturerProfileScreen extends StatelessWidget {
  const LecturerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('lecturers')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Error
        if (!snapshot.hasData || snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Failed to load profile')),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        // Firestore fields
        final String name = data['name'] ?? '';
        final String email = data['email'] ?? '';
        final String department = data['department'] ?? '';
        final int materialsCount = data['materialsCount'] ?? 0;
        final int questionsCount = data['questionCount'] ?? 0;
        final int studentsCount = data['studentsCount'] ?? 0;
        final int totalDownloads = data['totalDownloads'] ?? 0;

        final DateTime joinDate =
        (data['joinDate'] as Timestamp).toDate();

        final String formattedJoinDate =
        DateFormat('MMMM yyyy').format(joinDate);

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
                  formattedJoinDate,
                ),
                const SizedBox(height: 24),
                _buildAccountInfo(
                  email,
                  department,
                  formattedJoinDate,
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
      },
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
                  name.isNotEmpty ? name[0].toUpperCase() : 'L',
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
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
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
              Text(
                department,
                style: const TextStyle(color: Colors.white),
              ),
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

  Widget _roleChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Lecturer',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildAccountInfo(
      String email,
      String department,
      String joinDate,
      ) {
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
        _statRow(
          'Materials Uploaded',
          materials.toString(),
          Icons.cloud_upload,
          Colors.blue,
          'Questions Created',
          questions.toString(),
          Icons.quiz,
          Colors.purple,
        ),
        const SizedBox(height: 20),
        _statRow(
          'Students Taught',
          students.toString(),
          Icons.people,
          Colors.green,
          'Total Downloads',
          _formatNumber(downloads),
          Icons.download,
          Colors.orange,
        ),
      ],
    );
  }

  // ================= HELPERS =================

  Widget _statRow(
      String t1,
      String v1,
      IconData i1,
      Color c1,
      String t2,
      String v2,
      IconData i2,
      Color c2,
      ) {
    return Row(
      children: [
        Expanded(child: _statCard(t1, v1, i1, c1)),
        const SizedBox(width: 16),
        Expanded(child: _statCard(t2, v2, i2, c2)),
      ],
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

  Widget _buildLogoutButton(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        padding: const EdgeInsets.all(16),
      ),
      onPressed: () {
        FirebaseAuth.instance.signOut();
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

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}
