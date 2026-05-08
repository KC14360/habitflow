import 'package:flutter/material.dart';

class AppBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int requirement;
  final String requirementType; // 'streak', 'total', 'habits'
  final bool isUnlocked;

  const AppBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.requirement,
    required this.requirementType,
    this.isUnlocked = false,
  });

  AppBadge copyWith({bool? isUnlocked}) {
    return AppBadge(
      id: id, title: title, description: description, icon: icon, color: color,
      requirement: requirement, requirementType: requirementType,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

class AppBadges {
  static const List<AppBadge> all = [
    AppBadge(id: 'first_habit', title: 'Getting Started', description: 'Create your first habit', icon: Icons.rocket_launch_rounded, color: Color(0xFF6C63FF), requirement: 1, requirementType: 'habits'),
    AppBadge(id: 'streak_3', title: 'On Fire', description: 'Achieve a 3-day streak', icon: Icons.local_fire_department_rounded, color: Color(0xFFFF6B6B), requirement: 3, requirementType: 'streak'),
    AppBadge(id: 'streak_7', title: 'Week Warrior', description: 'Achieve a 7-day streak', icon: Icons.shield_rounded, color: Color(0xFF4ECDC4), requirement: 7, requirementType: 'streak'),
    AppBadge(id: 'streak_14', title: 'Two Week Titan', description: 'Achieve a 14-day streak', icon: Icons.military_tech_rounded, color: Color(0xFFFFE66D), requirement: 14, requirementType: 'streak'),
    AppBadge(id: 'streak_30', title: 'Monthly Master', description: 'Achieve a 30-day streak', icon: Icons.emoji_events_rounded, color: Color(0xFFFF9F43), requirement: 30, requirementType: 'streak'),
    AppBadge(id: 'streak_60', title: 'Habit Hero', description: 'Achieve a 60-day streak', icon: Icons.stars_rounded, color: Color(0xFFEE5A24), requirement: 60, requirementType: 'streak'),
    AppBadge(id: 'streak_100', title: 'Century Club', description: 'Achieve a 100-day streak', icon: Icons.diamond_rounded, color: Color(0xFF9B59B6), requirement: 100, requirementType: 'streak'),
    AppBadge(id: 'total_50', title: 'Fifty & Thriving', description: 'Complete 50 total habits', icon: Icons.trending_up_rounded, color: Color(0xFF00B894), requirement: 50, requirementType: 'total'),
    AppBadge(id: 'total_100', title: 'Century Mark', description: 'Complete 100 total habits', icon: Icons.workspace_premium_rounded, color: Color(0xFF6C5CE7), requirement: 100, requirementType: 'total'),
    AppBadge(id: 'total_500', title: 'Unstoppable', description: 'Complete 500 total habits', icon: Icons.bolt_rounded, color: Color(0xFFFD79A8), requirement: 500, requirementType: 'total'),
    AppBadge(id: 'habits_5', title: 'Multi-Tasker', description: 'Track 5 different habits', icon: Icons.apps_rounded, color: Color(0xFF00CEC9), requirement: 5, requirementType: 'habits'),
    AppBadge(id: 'habits_10', title: 'Habit Collector', description: 'Track 10 different habits', icon: Icons.collections_bookmark_rounded, color: Color(0xFFA29BFE), requirement: 10, requirementType: 'habits'),
  ];
}
