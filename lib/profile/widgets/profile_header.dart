import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String userRole;
  final int userLevel;
  final int userPoints;
  final int pointsToNextLevel;

  const ProfileHeader({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.userLevel,
    required this.userPoints,
    this.pointsToNextLevel = 50,
  });

  @override
  Widget build(BuildContext context) {
    // Get the first letter for the avatar
    final avatarLetter = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF3B82F6), // blue
            Color(0xFF9333EA), // purple
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Top row: avatar + info
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Text(
                  avatarLetter,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 6),
                  RoleChip(role: userRole),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          /// Level & points row
          Row(
            children: [
              const Icon(Icons.flash_on, color: Colors.yellow, size: 18),
              const SizedBox(width: 6),
              Text(
                'Level $userLevel',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.star, color: Colors.yellow, size: 18),
              const SizedBox(width: 6),
              Text(
                '$userPoints pts',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// Progress bar (calculate based on points)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _calculateProgressValue(),
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.yellow),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            '$pointsToNextLevel pts to level ${userLevel + 1}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  // Calculate progress value (0.0 to 1.0)
  double _calculateProgressValue() {
    // Simple calculation: assuming each level needs 200 points
    const pointsPerLevel = 200;
    final currentLevelPoints = userPoints % pointsPerLevel;
    return currentLevelPoints / pointsPerLevel;
  }
}

class RoleChip extends StatelessWidget {
  final String role;

  const RoleChip({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}