// lecturer_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:se_lab_project/profile/settings/settings_screen.dart';
import 'package:se_lab_project/learning_materials/models.dart';

class LecturerProfileScreen extends StatelessWidget {
  final AppUser? user; // Make it optional for backward compatibility
  final VoidCallback? onLogout; // Optional logout callback
  final Function(String)? onNavigate; // Navigation callback for bottom nav

  const LecturerProfileScreen({
    super.key,
    this.user,
    this.onLogout,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    // If user is provided as parameter, use it directly
    if (user != null) {
      // Debug: Check if user has all required fields
      print('Profile Screen: User received via parameter');
      print('Full Name: ${user!.fullName}');
      print('Email: ${user!.email}');
      print('Role: ${user!.role}');
      print('Profile Complete: ${user!.profileComplete}');
      print('Materials Count: ${user!.materialsCount}');

      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        body: _buildWithUserData(context, user!),
        bottomNavigationBar: _buildBottomNavigation(context),
      );
    }

    // Otherwise, fetch from Firebase (backward compatibility)
    print('Profile Screen: Fetching user from Firebase');
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: currentUser == null
          ? const Center(child: Text('No user logged in'))
          : FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User data not found'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          print('Profile Screen: Firestore data: $data');

          // Create AppUser from Firestore data
          final appUser = AppUser.fromMap({
            'uid': currentUser.uid,
            ...data,
          });

          return _buildWithUserData(context, appUser);
        },
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  Widget _buildWithUserData(BuildContext context, AppUser user) {
    // Calculate join date string (you should get this from Firestore if available)
    final createdAt = DateTime.now();
    final joinDate = "${createdAt.day}/${createdAt.month}/${createdAt.year}";

    // Use safe values
    final safeFullName = user.fullName.isNotEmpty ? user.fullName : 'Unknown User';
    final safeEmail = user.email.isNotEmpty ? user.email : 'No email';
    final safeRole = user.role.isNotEmpty ? user.role : 'Lecturer';
    final safeDepartment = user.department ?? 'Unknown Department';
    final safeMaterialsCount = user.materialsCount;
    final safeQuestionsCount = user.questionsCount;
    final safeStudentsCount = user.studentsCount;

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildCurvedHeader(
            context,
            safeFullName,
            safeEmail,
            safeRole,
            safeDepartment,
            joinDate,
            user, // Pass the user object
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildAccountInfo(
                  safeFullName,
                  safeEmail,
                  safeRole,
                  safeDepartment,
                  joinDate,
                ),
                const SizedBox(height: 24),
                _buildTeachingStats(
                  safeMaterialsCount,
                  safeQuestionsCount,
                  safeStudentsCount,
                ),
                const SizedBox(height: 24),
                _buildLogoutButton(context),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildCurvedHeader(BuildContext context, String fullName,
      String email, String role, String department, String joinDate, AppUser user) {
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
          // Top Row: Settings Icon Only (back arrow removed)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Settings Icon
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        currentUser: user, // Pass the user to SettingsScreen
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
          const SizedBox(height: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white,
                child: Text(
                  fullName.isNotEmpty ? fullName[0].toUpperCase() : 'L',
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
                      fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    _roleChip(role),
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
              Text(
                department,
                style: const TextStyle(color: Colors.white),
              ),
              const Spacer(),
              const Icon(Icons.calendar_month, color: Colors.white70, size: 18),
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

  Widget _roleChip(String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        role,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  // ================= ACCOUNT INFO =================
  Widget _buildAccountInfo(
      String fullName,
      String email,
      String role,
      String department,
      String joinDate,
      ) {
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
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _infoItemBox('Full Name', fullName, Colors.blue.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Email', email, Colors.green.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Role', role, Colors.orange.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Department', department, Colors.purple.shade50),
          const SizedBox(height: 12),
          _infoItemBox('Member Since', joinDate, Colors.pink.shade50),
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
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // ================= TEACHING STATS 4 BOXES =================
  Widget _buildTeachingStats(int materials, int questions, int students) {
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
            'Teaching Statistics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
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
                icon: Icons.menu_book,
              ),
              _statBox(
                label: 'Questions Created',
                value: questions.toString(),
                gradientColors: [Colors.green.shade200, Colors.green.shade400],
                icon: Icons.help_outline,
              ),
              _statBox(
                label: 'Students Taught',
                value: students.toString(),
                gradientColors: [Colors.orange.shade200, Colors.orange.shade400],
                icon: Icons.school,
              ),
              _statBox(
                label: 'Total Downloads',
                value: '0', // Placeholder - you might want to fetch this from Firestore
                gradientColors: [Colors.purple.shade200, Colors.purple.shade400],
                icon: Icons.download,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox({
    required String label,
    required String value,
    required List<Color> gradientColors,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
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
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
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
        onPressed: () async {
          // Show confirmation dialog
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
            // Use the provided onLogout callback if available, otherwise use Firebase
            if (onLogout != null) {
              onLogout!();
            } else {
              await FirebaseAuth.instance.signOut();
            }

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Logged out successfully'),
                backgroundColor: Colors.green,
              ),
            );

            // Navigate to login screen or home
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  // ================= BOTTOM NAVIGATION BAR =================
  Widget _buildBottomNavigation(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.analytics,
            label: 'Home',
            isActive: false,
            onTap: () {
              if (onNavigate != null) {
                onNavigate!('home');
              } else {
                Navigator.pop(context); // Fallback to go back
              }
            },
          ),
          _buildNavItem(
            icon: Icons.cloud_upload,
            label: 'Upload',
            isActive: false,
            onTap: () {
              if (onNavigate != null) {
                onNavigate!('learning-materials');
              } else {
                // You can navigate to upload screen here if needed
              }
            },
          ),
          _buildNavItem(
            icon: Icons.people,
            label: 'Students',
            isActive: false,
            onTap: () {
              if (onNavigate != null) {
                onNavigate!('students');
              } else {
                // You can navigate to students screen here if needed
              }
            },
          ),
          _buildNavItem(
            icon: Icons.person,
            label: 'Profile',
            isActive: true,
            onTap: () {
              // Already on profile page, do nothing
            },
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
            child: Icon(
              icon,
              color: isActive ? const Color(0xFF7C3AED) : const Color(0xFF999999),
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF7C3AED) : const Color(0xFF666666),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}