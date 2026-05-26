import 'package:flutter/material.dart';

class AppConstants {
  // App
  static const String appName = 'HabitFlow';
  static const String appVersion = '1.1.0';

  // Free Tier Limits
  static const int maxFreeHabits = 5;

  // XP System
  static const int xpPerCompletion = 10;
  static const int xpPerStreak3 = 25;
  static const int xpPerStreak7 = 50;
  static const int xpPerStreak14 = 100;
  static const int xpPerStreak30 = 250;
  static const int xpPerLevel = 100; // XP needed per level

  // Grace Days
  static const int graceDays = 1;

  // Categories
  static const Map<String, IconData> categoryIcons = {
    'health': Icons.favorite_rounded,
    'study': Icons.menu_book_rounded,
    'fitness': Icons.fitness_center_rounded,
    'custom': Icons.star_rounded,
  };

  static const Map<String, Color> categoryColors = {
    'health': Color(0xFFFF6B6B),
    'study': Color(0xFF4ECDC4),
    'fitness': Color(0xFFFFE66D),
    'custom': Color(0xFF95E1D3),
  };

  // Suggested Habits
  static const List<Map<String, String>> suggestedHabits = [
    {'title': 'Drink 8 glasses of water', 'category': 'health', 'emoji': '💧'},
    {'title': 'Morning meditation', 'category': 'health', 'emoji': '🧘'},
    {'title': 'Read for 30 minutes', 'category': 'study', 'emoji': '📖'},
    {'title': 'Review study notes', 'category': 'study', 'emoji': '📝'},
    {'title': '30 min workout', 'category': 'fitness', 'emoji': '💪'},
    {'title': 'Go for a walk', 'category': 'fitness', 'emoji': '🚶'},
    {'title': 'Journal before bed', 'category': 'custom', 'emoji': '📓'},
    {'title': 'No social media for 1 hour', 'category': 'custom', 'emoji': '📵'},
    {'title': 'Practice coding', 'category': 'study', 'emoji': '💻'},
    {'title': 'Eat a healthy breakfast', 'category': 'health', 'emoji': '🥗'},
    {'title': 'Stretching routine', 'category': 'fitness', 'emoji': '🤸'},
    {'title': 'Write 3 gratitudes', 'category': 'custom', 'emoji': '🙏'},
  ];

  // Mood emojis (1-5 scale)
  static const List<String> moodEmojis = ['😞', '😐', '😊', '😄', '🤩'];
  static const List<String> moodLabels = ['Rough', 'Okay', 'Good', 'Great', 'Amazing'];

  // Habit emoji options
  static const List<String> habitEmojis = [
    '💧', '🧘', '📖', '📝', '💪', '🚶', '📓', '📵', '💻', '🥗', '🤸', '🙏',
    '🏃', '🎯', '🌅', '🛌', '🎨', '🎵', '🧠', '💊', '🥤', '🍎', '🏋️', '🧹',
    '📚', '✍️', '🏊', '🚴', '🧘‍♂️', '🌿', '💤', '🎸', '🖥️', '🏠', '🐕', '🧪',
  ];

  // Days of week
  static const List<String> daysOfWeek = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> daysOfWeekFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}

// Color palette
class AppColors {
  // Primary gradient
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF8B83FF);
  static const Color primaryDark = Color(0xFF5A52D5);

  // Accent
  static const Color accent = Color(0xFFFF6584);
  static const Color accentLight = Color(0xFFFF8FA3);

  // Semantic
  static const Color success = Color(0xFF00C9A7);
  static const Color warning = Color(0xFFFFBE0B);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF4ECDC4);

  // Neutral (Light mode)
  static const Color backgroundLight = Color(0xFFF8F9FE);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color dividerLight = Color(0xFFE5E7EB);

  // Neutral (Dark mode)
  static const Color backgroundDark = Color(0xFF0F0E17);
  static const Color surfaceDark = Color(0xFF1A1A2E);
  static const Color cardDark = Color(0xFF232336);
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color dividerDark = Color(0xFF374151);

  // Streak colors
  static const Color streakFire = Color(0xFFFF9F43);
  static const Color streakFireHot = Color(0xFFEE5A24);

  // Category colors
  static const Color health = Color(0xFFFF6B6B);
  static const Color study = Color(0xFF4ECDC4);
  static const Color fitness = Color(0xFFFFE66D);
  static const Color custom = Color(0xFF95E1D3);

  // Premium gold
  static const Color premiumGold = Color(0xFFFFD700);
  static const Color premiumGradientStart = Color(0xFFFFD700);
  static const Color premiumGradientEnd = Color(0xFFFFA500);

  // Mood colors (1-5)
  static const List<Color> moodColors = [
    Color(0xFFFF6B6B), // 1 - rough
    Color(0xFFFFBE0B), // 2 - okay
    Color(0xFF4ECDC4), // 3 - good
    Color(0xFF00C9A7), // 4 - great
    Color(0xFF6C63FF), // 5 - amazing
  ];

  // Gradient pairs for various contexts
  static const List<List<Color>> cardGradients = [
    [Color(0xFF6C63FF), Color(0xFF8B83FF)],
    [Color(0xFFFF6584), Color(0xFFFF8FA3)],
    [Color(0xFF00C9A7), Color(0xFF4ECDC4)],
    [Color(0xFFFF9F43), Color(0xFFFFBE0B)],
  ];

  // Glassmorphism
  static const Color glassLight = Color(0x40FFFFFF);
  static const Color glassDark = Color(0x20FFFFFF);
  static const Color glassBorderLight = Color(0x30FFFFFF);
  static const Color glassBorderDark = Color(0x15FFFFFF);

  // Streak tier colors
  static const Color streakBronze = Color(0xFFCD7F32);
  static const Color streakSilver = Color(0xFFC0C0C0);
  static const Color streakGold = Color(0xFFFFD700);
  static const Color streakDiamond = Color(0xFFB9F2FF);
}
