import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit_model.dart';
import '../models/completion_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

import '../utils/helpers.dart';
import '../utils/constants.dart';

class HabitProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();
  final Uuid _uuid = const Uuid();

  String? _userId;
  List<HabitModel> _habits = [];
  final Map<String, Map<String, bool>> _completions = {}; // habitId -> {date: bool}
  final Map<String, List<String>> _completionDates = {}; // habitId -> [dates]
  final Map<String, Map<String, int>> _completionMoods = {}; // habitId -> {date: moodRating}
  bool _isLoading = false;
  String? _error;
  bool _isPremium = false;

  List<HabitModel> get habits => _habits;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<HabitModel> get todaysHabits {
    final now = DateTime.now();
    return _habits.where((h) => h.frequency.isScheduledForDay(now)).toList();
  }

  int get todayCompletedCount {
    return todaysHabits.where((h) => isCompletedToday(h.id)).length;
  }

  double get todayCompletionPercentage {
    if (todaysHabits.isEmpty) return 0;
    return todayCompletedCount / todaysHabits.length;
  }

  bool canAddHabit() => _isPremium || _habits.length < AppConstants.maxFreeHabits;

  void setUser(String userId, bool isPremium) {
    _userId = userId;
    _isPremium = isPremium;
    loadHabits();
  }

  Future<void> loadHabits() async {
    if (_userId == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      if (_userId == 'guest') {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return;
      }
      _habits = await _firestoreService.getHabits(_userId!);
      // Load today's completions
      final today = Helpers.formatDate(DateTime.now());
      if (_habits.isNotEmpty) {
        final ids = _habits.map((h) => h.id).toList();
        final todayCompletions = await _firestoreService.getCompletionsForDate(_userId!, ids, today);
        for (final entry in todayCompletions.entries) {
          _completions.putIfAbsent(entry.key, () => {});
          _completions[entry.key]![today] = entry.value;
        }
      }
      // Load completion history for streaks
      for (final habit in _habits) {
        final completions = await _firestoreService.getCompletions(_userId!, habit.id);
        _completionDates[habit.id] = completions.where((c) => c.completed).map((c) => c.date).toList();
      }
      _error = null;
    } catch (e) {
      _error = 'Failed to load habits: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addHabit({
    required String title,
    required HabitCategory category,
    required HabitFrequency frequency,
    TimeOfDay? reminderTime,
    String? description,
    String? iconEmoji,
    DateTime? startDate,
  }) async {
    if (_userId == null) return false;
    if (!canAddHabit()) return false;

    final habit = HabitModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      iconEmoji: iconEmoji,
      category: category,
      frequency: frequency,
      reminderTime: reminderTime,
      createdAt: DateTime.now(),
      timezone: DateTime.now().timeZoneName,
      startDate: startDate,
      sortOrder: _habits.length,
    );

    try {
      if (_userId != 'guest') await _firestoreService.addHabit(_userId!, habit);
      _habits.add(habit);
      _completionDates[habit.id] = [];
      if (reminderTime != null) {
        await _notificationService.scheduleHabitReminder(
          notificationId: habit.id.hashCode,
          habitTitle: habit.title,
          time: reminderTime,
          specificDays: frequency.type == FrequencyType.specificDays ? frequency.specificDays : null,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add habit: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateHabit(HabitModel habit) async {
    if (_userId == null) return false;
    try {
      if (_userId != 'guest') await _firestoreService.updateHabit(_userId!, habit);
      final index = _habits.indexWhere((h) => h.id == habit.id);
      if (index != -1) _habits[index] = habit;
      // Update reminder
      await _notificationService.cancelHabitReminder(habit.id.hashCode);
      if (habit.reminderTime != null) {
        await _notificationService.scheduleHabitReminder(
          notificationId: habit.id.hashCode,
          habitTitle: habit.title,
          time: habit.reminderTime!,
          specificDays: habit.frequency.type == FrequencyType.specificDays ? habit.frequency.specificDays : null,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update habit: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteHabit(String habitId) async {
    if (_userId == null) return false;
    try {
      if (_userId != 'guest') await _firestoreService.deleteHabit(_userId!, habitId);
      _habits.removeWhere((h) => h.id == habitId);
      _completions.remove(habitId);
      _completionDates.remove(habitId);
      _completionMoods.remove(habitId);
      await _notificationService.cancelHabitReminder(habitId.hashCode);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete habit: $e';
      notifyListeners();
      return false;
    }
  }

  bool isCompletedToday(String habitId) {
    final today = Helpers.formatDate(DateTime.now());
    return _completions[habitId]?[today] ?? false;
  }

  bool isCompletedOnDate(String habitId, String date) {
    return _completions[habitId]?[date] ?? _completionDates[habitId]?.contains(date) ?? false;
  }

  Future<int> toggleCompletion(String habitId, {int? moodRating, String? note}) async {
    if (_userId == null) return 0;
    final today = Helpers.formatDate(DateTime.now());
    final wasCompleted = isCompletedToday(habitId);

    // Optimistic update
    _completions.putIfAbsent(habitId, () => {});
    _completions[habitId]![today] = !wasCompleted;
    if (!wasCompleted) {
      _completionDates.putIfAbsent(habitId, () => []);
      _completionDates[habitId]!.add(today);
      // Track mood if provided
      if (moodRating != null) {
        _completionMoods.putIfAbsent(habitId, () => {});
        _completionMoods[habitId]![today] = moodRating;
      }
    } else {
      _completionDates[habitId]?.remove(today);
      _completionMoods[habitId]?.remove(today);
    }
    notifyListeners();

    try {
      if (!wasCompleted) {
        final completion = CompletionModel(
          date: today,
          completed: true,
          timestamp: DateTime.now(),
          xpEarned: AppConstants.xpPerCompletion,
          moodRating: moodRating,
          note: note,
          timezone: DateTime.now().timeZoneName,
        );
        if (_userId != 'guest') await _firestoreService.setCompletion(_userId!, habitId, completion);
        return AppConstants.xpPerCompletion;
      } else {
        if (_userId != 'guest') await _firestoreService.removeCompletion(_userId!, habitId, today);
        return -AppConstants.xpPerCompletion;
      }
    } catch (e) {
      // Revert optimistic update
      _completions[habitId]![today] = wasCompleted;
      if (wasCompleted) {
        _completionDates[habitId]!.add(today);
      } else {
        _completionDates[habitId]?.remove(today);
        _completionMoods[habitId]?.remove(today);
      }
      notifyListeners();
      return 0;
    }
  }

  int getCurrentStreak(String habitId) {
    final dates = _completionDates[habitId] ?? [];
    return Helpers.calculateCurrentStreak(dates, graceDays: AppConstants.graceDays);
  }

  int getLongestStreak(String habitId) {
    final dates = _completionDates[habitId] ?? [];
    return Helpers.calculateLongestStreak(dates);
  }

  double getCompletionRate(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first);
    final dates = _completionDates[habitId] ?? [];
    return Helpers.calculateCompletionRate(dates, habit.createdAt);
  }

  List<String> getCompletionDatesForHabit(String habitId) {
    return _completionDates[habitId] ?? [];
  }

  int get overallCurrentStreak {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => getCurrentStreak(h.id)).reduce((a, b) => a > b ? a : b);
  }

  /// Get the mood rating for a specific habit on a specific date.
  int? getMoodForDate(String habitId, String date) {
    return _completionMoods[habitId]?[date];
  }

  /// Get all mood ratings for a habit as a date -> mood map.
  Map<String, int> getMoodHistory(String habitId) {
    return Map<String, int>.unmodifiable(_completionMoods[habitId] ?? {});
  }
}
