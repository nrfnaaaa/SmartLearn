import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';
import 'help_support_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _settingsCard(
              context,
              icon: Icons.edit,
              title: 'Edit Profile',
              subtitle: 'Update your personal information',
              screen: const EditProfileScreen(),
              gradientColors: const [Color(0xFF3B82F6), Color(0xFF6366F1)],
            ),
            const SizedBox(height: 16),
            _settingsCard(
              context,
              icon: Icons.notifications,
              title: 'Notifications',
              subtitle: 'Manage alerts and reminders',
              screen: const NotificationsScreen(),
              gradientColors: const [Color(0xFF8B5CF6), Color(0xFF9333EA)],
            ),
            const SizedBox(height: 16),
            _settingsCard(
              context,
              icon: Icons.lock,
              title: 'Privacy',
              subtitle: 'Security and privacy options',
              screen: const PrivacyScreen(),
              gradientColors: const [Color(0xFF22C55E), Color(0xFF16A34A)],
            ),
            const SizedBox(height: 16),
            _settingsCard(
              context,
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'FAQs and contact support',
              screen: const HelpSupportScreen(),
              gradientColors: const [Color(0xFFF59E0B), Color(0xFFF97316)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Widget screen,
        required List<Color> gradientColors,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}
