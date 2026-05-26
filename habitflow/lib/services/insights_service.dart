import '../utils/helpers.dart';
import '../utils/constants.dart';

class InsightsService {
  /// Generate a list of insight messages based on habit data.
  /// Returns a list of InsightMessage objects.
  static List<InsightMessage> generateInsights({
    required List<HabitInsightData> habits,
    required int userLevel,
    required int userXp,
    required int xpForNextLevel,
  }) {
    final List<InsightMessage> insights = [];

    // Level-up / XP insight
    final xpNeeded = xpForNextLevel - userXp;
    if (xpNeeded > 0) {
      insights.add(InsightMessage(
        message: '$xpNeeded XP to level ${userLevel + 1} — complete habits to level up!',
        emoji: '⚡',
        type: InsightType.milestone,
      ));
    }

    if (habits.isEmpty) {
      insights.add(const InsightMessage(
        message: 'Create your first habit to start your personal growth journey!',
        emoji: '🌱',
        type: InsightType.tip,
      ));
      return insights;
    }

    // Check streak-at-risk warnings
    for (final habit in habits) {
      if (habit.currentStreak > 0 && !habit.completedToday) {
        insights.add(InsightMessage(
          message: 'Your "${habit.title}" streak of ${habit.currentStreak} days is at risk — complete it today!',
          emoji: '⚠️',
          type: InsightType.warning,
        ));
      }
    }

    // Highest completion rate habit
    HabitInsightData? bestHabit;
    double highestRate = -1;
    for (final habit in habits) {
      if (habit.completionRate > highestRate) {
        highestRate = habit.completionRate;
        bestHabit = habit;
      }
    }
    if (bestHabit != null && highestRate >= 75) {
      insights.add(InsightMessage(
        message: '"${bestHabit.title}" is your best performer at ${highestRate.toStringAsFixed(0)}% consistency!',
        emoji: '🏆',
        type: InsightType.achievement,
      ));
    }

    // High current streak motivational insight
    for (final habit in habits) {
      if (habit.currentStreak >= 5) {
        insights.add(InsightMessage(
          message: 'Your "${habit.title}" streak is at ${habit.currentStreak} days — don\'t break the chain!',
          emoji: '🔥',
          type: InsightType.motivation,
        ));
      }
    }

    // Most productive weekday insight
    final List<String> allCompletionDates = [];
    for (final habit in habits) {
      allCompletionDates.addAll(habit.completionDates);
    }
    final productiveWeekday = Helpers.getMostProductiveWeekday(allCompletionDates);
    if (productiveWeekday != null) {
      final dayName = AppConstants.daysOfWeekFull[productiveWeekday - 1];
      insights.add(InsightMessage(
        message: 'You are most consistent on $dayName — plan your most critical habits then!',
        emoji: '📈',
        type: InsightType.tip,
      ));
    }

    // Generic fallback if empty
    if (insights.isEmpty) {
      insights.add(const InsightMessage(
        message: 'Keep going! Consistency is the secret to building lasting habits.',
        emoji: '💪',
        type: InsightType.motivation,
      ));
    }

    return insights;
  }
}

class InsightMessage {
  final String message;
  final String emoji;
  final InsightType type;

  const InsightMessage({
    required this.message,
    required this.emoji,
    required this.type,
  });
}

enum InsightType { motivation, achievement, warning, tip, milestone }

class HabitInsightData {
  final String id;
  final String title;
  final int currentStreak;
  final int longestStreak;
  final double completionRate;
  final int totalCompletions;
  final List<String> completionDates;
  final bool completedToday;

  const HabitInsightData({
    required this.id,
    required this.title,
    required this.currentStreak,
    required this.longestStreak,
    required this.completionRate,
    required this.totalCompletions,
    required this.completionDates,
    required this.completedToday,
  });
}
