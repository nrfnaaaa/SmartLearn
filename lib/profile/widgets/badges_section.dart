import 'package:flutter/material.dart';
import '../models/user_badge.dart';

class BadgesSection extends StatelessWidget {
  const BadgesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<UserBadge> badges = [
      UserBadge(name: 'First Quiz', icon: Icons.emoji_events, completed: true, color: Colors.blue),
      UserBadge(name: 'Quick Learner', icon: Icons.lightbulb, completed: true, color: Colors.purple),
      UserBadge(name: 'Stay Focus', icon: Icons.center_focus_strong, completed: true, color: Colors.green),
      UserBadge(name: 'Quiz Master', icon: Icons.calculate, completed: true, color: Colors.orange),
      UserBadge(name: 'Perfect Score', icon: Icons.star, completed: false, color: Colors.red),
      UserBadge(name: 'Dedicated', icon: Icons.favorite, completed: false, color: Colors.teal),
      UserBadge(name: 'Knowledge Seeker', icon: Icons.shield, completed: false, color: Colors.indigo),
      UserBadge(name: 'Speed Demon', icon: Icons.flash_on, completed: false, color: Colors.amber),
    ];

    final List<Map<String, UserBadge>> badgePairs = [
      {'earned': badges[0], 'locked': badges[4]},
      {'earned': badges[1], 'locked': badges[5]},
      {'earned': badges[2], 'locked': badges[6]},
      {'earned': badges[3], 'locked': badges[7]},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Badges (${badges.where((b) => b.completed).length}/${badges.length})',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = 4;
            final spacing = 16.0;
            final itemWidth = (constraints.maxWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount;
            const double itemHeight = 100; // fixed height for all boxes

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: badgePairs.map((pair) {
                return SizedBox(
                  width: itemWidth,
                  child: Column(
                    children: [
                      SizedBox(
                        width: itemWidth,
                        height: itemHeight,
                        child: _buildBadgeBox(pair['earned']!, true),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: itemWidth,
                        height: itemHeight,
                        child: _buildBadgeBox(pair['locked']!, false),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBadgeBox(UserBadge badge, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isCompleted ? badge.color : Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            badge.icon,
            size: 24,
            color: isCompleted ? Colors.white : Colors.grey[600],
          ),
          const SizedBox(height: 6),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isCompleted ? Colors.white : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
