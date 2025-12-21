import 'package:flutter/material.dart';

class UserBadge {
  final String name;
  final IconData icon;
  final bool completed;
  final Color color;

  const UserBadge({
    required this.name,
    required this.icon,
    required this.completed,
    required this.color,
  });
}
