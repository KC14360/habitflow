import 'package:intl/intl.dart';
import 'constants.dart';

class Helpers {
  /// Format date as YYYY-MM-DD
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Format date for display (e.g., "Mon, Jan 1")
  static String formatDateDisplay(DateTime date) {
    return DateFormat('E, MMM d').format(date);
  }

  /// Format date for display (e.g., "January 1, 2026")
  static String formatDateFull(DateTime date) {
    return DateFormat('MMMM d, yyyy').format(date);
  }

  /// Format date with timezone (e.g., "Sun, May 25, 2026 • 9:43 AM IST")
  static String formatDateTimeWithTimezone(DateTime date) {
    final dateStr = DateFormat('E, MMM d, yyyy').format(date);
    final timeStr = DateFormat('h:mm a').format(date);
    final tz = getTimezoneAbbreviation(date);
    return '$dateStr • $timeStr $tz';
  }

  /// Format precise time with seconds (e.g., "9:43:32 AM")
  static String formatPreciseTime(DateTime date) {
    return DateFormat('h:mm:ss a').format(date);
  }

  /// Get timezone abbreviation from DateTime offset
  static String getTimezoneAbbreviation(DateTime date) {
    final offset = date.timeZoneOffset;
    final hours = offset.inHours;
    final minutes = offset.inMinutes.remainder(60).abs();
    final sign = hours >= 0 ? '+' : '';
    if (minutes == 0) {
      return 'UTC$sign$hours';
    }
    return 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  /// Format as relative date ("Today", "Yesterday", or formatted date)
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateOnly).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff == -1) return 'Tomorrow';
    if (diff > 0 && diff < 7) return '$diff days ago';
    return formatDateDisplay(date);
  }

  /// Format created-at timestamp (e.g., "Created May 25, 2026 at 9:43 AM")
  static String formatCreatedAt(DateTime date) {
    final dateStr = DateFormat('MMM d, yyyy').format(date);
    final timeStr = DateFormat('h:mm a').format(date);
    return 'Created $dateStr at $timeStr';
  }

  /// Format day and month for compact display (e.g., "25 May")
  static String formatDayMonth(DateTime date) {
    return DateFormat('d MMM').format(date);
  }

  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) return 'Good Night';
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  /// Format time for display (e.g., "9:43 AM")
  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  /// Calculate current streak for a habit
  static int calculateCurrentStreak(List<String> completionDates, {int graceDays = 1}) {
    if (completionDates.isEmpty) return 0;
    final sorted = List<String>.from(completionDates)..sort((a, b) => b.compareTo(a));
    final today = formatDate(DateTime.now());
    final yesterday = formatDate(DateTime.now().subtract(const Duration(days: 1)));

    // If not completed today or yesterday, streak is 0
    if (sorted.first != today && sorted.first != yesterday) {
      // Check grace days
      final lastDate = DateTime.parse(sorted.first);
      final diff = DateTime.now().difference(lastDate).inDays;
      if (diff > graceDays + 1) return 0;
    }

    int streak = 0;
    DateTime checkDate = DateTime.now();

    // If not completed today, start from yesterday
    if (!sorted.contains(today)) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    int missedInGrace = 0;
    for (int i = 0; i < 365; i++) {
      final dateStr = formatDate(checkDate);
      if (sorted.contains(dateStr)) {
        streak++;
        missedInGrace = 0;
      } else {
        missedInGrace++;
        if (missedInGrace > graceDays) break;
      }
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Calculate longest streak
  static int calculateLongestStreak(List<String> completionDates) {
    if (completionDates.isEmpty) return 0;
    final sorted = List<String>.from(completionDates)..sort();
    int longest = 1;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final prev = DateTime.parse(sorted[i - 1]);
      final curr = DateTime.parse(sorted[i]);
      if (curr.difference(prev).inDays == 1) {
        current++;
        if (current > longest) longest = current;
      } else if (curr.difference(prev).inDays > 1) {
        current = 1;
      }
    }
    return longest;
  }

  /// Calculate completion rate
  static double calculateCompletionRate(List<String> completionDates, DateTime createdAt) {
    final totalDays = DateTime.now().difference(createdAt).inDays + 1;
    if (totalDays <= 0) return 0;
    return (completionDates.length / totalDays * 100).clamp(0, 100);
  }

  /// Calculate level from XP
  static int calculateLevel(int xp) {
    return (xp / AppConstants.xpPerLevel).floor() + 1;
  }

  /// Calculate XP progress within current level
  static double calculateLevelProgress(int xp) {
    return (xp % AppConstants.xpPerLevel) / AppConstants.xpPerLevel;
  }

  /// Validate email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Validate habit title
  static String? validateHabitTitle(String? value) {
    if (value == null || value.trim().isEmpty) return 'Habit title is required';
    if (value.trim().length < 2) return 'Title must be at least 2 characters';
    if (value.trim().length > 50) return 'Title must be under 50 characters';
    return null;
  }

  /// Get days in a month
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Get start of week (Monday)
  static DateTime startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  /// Get dates for last N days
  static List<String> getLastNDays(int n) {
    return List.generate(n, (i) => formatDate(DateTime.now().subtract(Duration(days: i))));
  }

  /// Get the most productive day of the week from completion dates
  static int? getMostProductiveWeekday(List<String> completionDates) {
    if (completionDates.isEmpty) return null;
    final Map<int, int> dayCounts = {};
    for (final date in completionDates) {
      try {
        final weekday = DateTime.parse(date).weekday;
        dayCounts[weekday] = (dayCounts[weekday] ?? 0) + 1;
      } catch (_) {}
    }
    if (dayCounts.isEmpty) return null;
    return dayCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}
