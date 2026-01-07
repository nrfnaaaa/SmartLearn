// profile/widgets/badges_section.dart
import 'package:flutter/material.dart';

class BadgesSection extends StatelessWidget {
  final List<Map<String, dynamic>> badges;

  const BadgesSection({
    super.key,
    required this.badges,
  });

  @override
  Widget build(BuildContext context) {
    final displayBadges = badges.length >= 8 ? badges.sublist(0, 8) : badges;
    final unlockedCount = displayBadges.where((b) => b['isUnlocked'] == true).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'Your Badges',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.help_outline, size: 20),
                  onPressed: () => _showBadgesHelpDialog(context),
                  tooltip: 'Tap badges to see descriptions',
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$unlockedCount/${displayBadges.length} unlocked',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: () => _showBadgesHelpDialog(context),
                  child: Text(
                    'Tap badges for details',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Top Row - 4 badges
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (int i = 0; i < 4 && i < displayBadges.length; i++)
              _buildBadgeItem(context, displayBadges[i]),
          ],
        ),
        const SizedBox(height: 16),

        // Bottom Row - 4 badges
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (int i = 4; i < 8 && i < displayBadges.length; i++)
              _buildBadgeItem(context, displayBadges[i]),
          ],
        ),

        if (displayBadges.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.badge_outlined, size: 60, color: Colors.grey[400]),
                const SizedBox(height: 12),
                const Text(
                  'No badges available',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBadgeItem(BuildContext context, Map<String, dynamic> badge) {
    final isUnlocked = badge['isUnlocked'] == true;
    final badgeName = badge['name']?.toString() ?? 'Badge';
    final description = badge['description']?.toString() ?? '';
    final badgeId = badge['id']?.toString() ?? badgeName.toLowerCase().replaceAll(' ', '_');
    final badgeColor = _getBadgeColor(badgeId);

    return GestureDetector(
      onTap: () => _showBadgeDetails(context, badgeName, description, isUnlocked, badgeColor, badgeId),
      child: Tooltip(
        message: description,
        waitDuration: const Duration(milliseconds: 500),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: isUnlocked ? _getLightColor(badgeColor) : Colors.grey[200],
                shape: BoxShape.circle,
                border: Border.all(
                  color: isUnlocked ? badgeColor : Colors.grey[400]!,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  _getBadgeIcon(badgeId),
                  size: 32,
                  color: isUnlocked ? badgeColor : Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              badgeName,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: isUnlocked ? Colors.black87 : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            if (!isUnlocked)
              const Icon(
                Icons.lock,
                size: 12,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  void _showBadgeDetails(BuildContext context, String name, String description, bool isUnlocked, Color badgeColor, String badgeId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: badgeColor, width: 3),
        ),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _getBadgeIcon(badgeId),
                    size: 32,
                    color: badgeColor,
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
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isUnlocked ? Colors.green : Colors.grey[700],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUnlocked ? Icons.check_circle : Icons.lock,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isUnlocked ? 'UNLOCKED' : 'LOCKED',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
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
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DESCRIPTION',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: badgeColor,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getLightColor(badgeColor),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  description,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUnlocked ? Colors.green[50] : Colors.orange[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isUnlocked ? Colors.green : Colors.orange,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isUnlocked ? Icons.celebration : Icons.school,
                      color: isUnlocked ? Colors.green : Colors.orange,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUnlocked ? 'CONGRATULATIONS!' : 'HOW TO UNLOCK',
                            style: TextStyle(
                              color: isUnlocked ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isUnlocked
                                ? 'You have successfully earned this badge!'
                                : 'Complete the requirements to unlock this badge',
                            style: TextStyle(
                              color: isUnlocked ? Colors.green[800] : Colors.orange[800],
                              fontWeight: FontWeight.w600,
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
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showBadgesHelpDialog(context);
                  },
                  icon: Icon(Icons.help_outline, color: badgeColor),
                  label: Text(
                    'More Info',
                    style: TextStyle(color: badgeColor, fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: badgeColor),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: badgeColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 3,
                    shadowColor: badgeColor.withOpacity(0.5),
                  ),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBadgesHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.help, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Text(
                'ABOUT BADGES',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How to view badge details:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _buildHelpItem('Tap and hold any badge', 'Shows a quick tooltip with description'),
              _buildHelpItem('Tap any badge', 'Opens detailed colored view with unlock status'),
              const SizedBox(height: 16),
              const Text(
                'Badge Status:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'UNLOCKED - You have earned this badge!',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock, color: Colors.grey),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'LOCKED - Complete requirements to unlock',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showAllBadgesList(context);
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  backgroundColor: Colors.blue[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Colors.blue),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.list, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'VIEW ALL BADGES LIST',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'GOT IT!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllBadgesList(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.purple,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.badge, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Text(
                'ALL BADGES',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: badges.map((badge) {
              final isUnlocked = badge['isUnlocked'] == true;
              final badgeId = badge['id']?.toString() ?? '';
              final badgeColor = _getBadgeColor(badgeId);
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _showBadgeDetails(
                      context,
                      badge['name'] ?? 'Badge',
                      badge['description'] ?? '',
                      isUnlocked,
                      badgeColor,
                      badgeId
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: badgeColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getLightColor(badgeColor),
                        shape: BoxShape.circle,
                        border: Border.all(color: badgeColor, width: 2),
                      ),
                      child: Center(
                        child: Icon(
                          _getBadgeIcon(badgeId),
                          size: 24,
                          color: badgeColor,
                        ),
                      ),
                    ),
                    title: Text(
                      badge['name'] ?? 'Badge',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      badge['description'] ?? '',
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isUnlocked ? Colors.green : Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUnlocked ? Icons.check : Icons.lock,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isUnlocked ? 'EARNED' : 'LOCKED',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'CLOSE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    '!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(
              description,
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Color _getLightColor(Color baseColor) {
    // Return a light version of the color (not transparent)
    if (baseColor == Colors.blue) return const Color(0xFFE3F2FD); // Light blue
    if (baseColor == Colors.purple) return const Color(0xFFF3E5F5); // Light purple
    if (baseColor == Colors.orange) return const Color(0xFFFFF3E0); // Light orange
    if (baseColor == const Color(0xFFFFD700)) return const Color(0xFFFFFDE7); // Light gold
    if (baseColor == Colors.green) return const Color(0xFFE8F5E9); // Light green
    if (baseColor == Colors.red) return const Color(0xFFFFEBEE); // Light red
    if (baseColor == Colors.teal) return const Color(0xFFE0F2F1); // Light teal
    if (baseColor == Colors.cyan) return const Color(0xFFE0F7FA); // Light cyan
    return Colors.grey[100]!;
  }

  IconData _getBadgeIcon(String badgeId) {
    switch (badgeId) {
      case 'first_quiz':
        return Icons.play_arrow_rounded;
      case 'quiz_master':
        return Icons.quiz_rounded;
      case 'expert':
        return Icons.school_rounded;
      case 'perfect_score':
        return Icons.emoji_events_rounded;
      case 'subject_master':
        return Icons.star_rounded;
      case 'high_scorer':
        return Icons.trending_up_rounded;
      case 'consistent':
        return Icons.timelapse_rounded;
      case 'beginner':
        return Icons.flash_on_rounded;
      default:
        if (badgeId.contains('first')) return Icons.play_arrow_rounded;
        if (badgeId.contains('quiz')) return Icons.quiz_rounded;
        if (badgeId.contains('expert')) return Icons.school_rounded;
        if (badgeId.contains('perfect')) return Icons.emoji_events_rounded;
        if (badgeId.contains('subject')) return Icons.star_rounded;
        if (badgeId.contains('high')) return Icons.trending_up_rounded;
        if (badgeId.contains('consistent')) return Icons.timelapse_rounded;
        if (badgeId.contains('beginner')) return Icons.flash_on_rounded;
        return Icons.badge_rounded;
    }
  }

  Color _getBadgeColor(String badgeId) {
    switch (badgeId) {
      case 'first_quiz':
        return Colors.blue;
      case 'quiz_master':
        return Colors.purple;
      case 'expert':
        return Colors.orange;
      case 'perfect_score':
        return const Color(0xFFFFD700); // Gold
      case 'subject_master':
        return Colors.green;
      case 'high_scorer':
        return Colors.red;
      case 'consistent':
        return Colors.teal;
      case 'beginner':
        return Colors.cyan;
      default:
        if (badgeId.contains('first')) return Colors.blue;
        if (badgeId.contains('quiz')) return Colors.purple;
        if (badgeId.contains('expert')) return Colors.orange;
        if (badgeId.contains('perfect')) return const Color(0xFFFFD700);
        if (badgeId.contains('subject')) return Colors.green;
        if (badgeId.contains('high')) return Colors.red;
        if (badgeId.contains('consistent')) return Colors.teal;
        if (badgeId.contains('beginner')) return Colors.cyan;
        return Colors.blueGrey;
    }
  }
}