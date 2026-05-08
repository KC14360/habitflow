import 'package:flutter/material.dart';

import '../utils/helpers.dart';

class AnalyticsProvider extends ChangeNotifier {
  // ignore: unused_field — _userId is accessed via getter
  String? _userId;
  bool _isLoading = false;

  String? get userId => _userId;

  // Weekly data: dayIndex -> completionCount
  Map<int, int> _weeklyData = {};
  // Monthly data: date -> completionCount
  Map<String, int> _monthlyData = {};
  // Heatmap data: date -> completion percentage
  Map<String, double> _heatmapData = {};
  // Habit breakdown: habitId -> {name, rate, streak}
  List<Map<String, dynamic>> _habitBreakdown = [];
  double _dailyCompletionPct = 0;

  Map<int, int> get weeklyData => _weeklyData;
  Map<String, int> get monthlyData => _monthlyData;
  Map<String, double> get heatmapData => _heatmapData;
  List<Map<String, dynamic>> get habitBreakdown => _habitBreakdown;
  double get dailyCompletionPct => _dailyCompletionPct;
  bool get isLoading => _isLoading;

  void setUser(String userId) {
    _userId = userId;
  }

  Future<void> loadAnalytics(List<Map<String, dynamic>> habitsWithCompletions) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final today = Helpers.formatDate(now);
      // ignore: unused_local_variable — used below in completions check

      // Reset
      _weeklyData = {};
      _monthlyData = {};
      _heatmapData = {};
      _habitBreakdown = [];

      int todayTotal = 0;
      int todayCompleted = 0;

      for (final item in habitsWithCompletions) {
        final String habitId = item['id'];
        final String habitTitle = item['title'];
        final List<String> dates = List<String>.from(item['dates'] ?? []);
        final DateTime createdAt = item['createdAt'] as DateTime;

        // Habit breakdown
        final currentStreak = Helpers.calculateCurrentStreak(dates);
        final completionRate = Helpers.calculateCompletionRate(dates, createdAt);
        _habitBreakdown.add({
          'id': habitId,
          'title': habitTitle,
          'streak': currentStreak,
          'rate': completionRate,
          'totalCompletions': dates.length,
        });

        // Today
        final isScheduledToday = item['isScheduledToday'] ?? true;
        if (isScheduledToday) {
          todayTotal++;
          if (dates.contains(today)) todayCompleted++;
        }

        // Weekly data (last 7 days)
        for (int i = 0; i < 7; i++) {
          final date = Helpers.formatDate(now.subtract(Duration(days: 6 - i)));
          if (dates.contains(date)) {
            _weeklyData[i] = (_weeklyData[i] ?? 0) + 1;
          }
        }

        // Monthly data & heatmap (last 30 days)
        for (int i = 0; i < 30; i++) {
          final date = Helpers.formatDate(now.subtract(Duration(days: 29 - i)));
          if (dates.contains(date)) {
            _monthlyData[date] = (_monthlyData[date] ?? 0) + 1;
          }
        }
      }

      // Calculate heatmap percentages
      final totalHabits = habitsWithCompletions.length;
      if (totalHabits > 0) {
        for (int i = 0; i < 90; i++) {
          final date = Helpers.formatDate(now.subtract(Duration(days: 89 - i)));
          int completedOnDate = 0;
          for (final item in habitsWithCompletions) {
            final dates = List<String>.from(item['dates'] ?? []);
            if (dates.contains(date)) completedOnDate++;
          }
          _heatmapData[date] = completedOnDate / totalHabits;
        }
      }

      _dailyCompletionPct = todayTotal > 0 ? todayCompleted / todayTotal : 0;

      // Sort breakdown by completion rate
      _habitBreakdown.sort((a, b) => (b['rate'] as double).compareTo(a['rate'] as double));
    } catch (e) {
      debugPrint('Analytics error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
