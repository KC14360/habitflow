import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum HabitCategory {
  health,
  study,
  fitness,
  custom;

  String get displayName {
    switch (this) {
      case HabitCategory.health:
        return 'Health';
      case HabitCategory.study:
        return 'Study';
      case HabitCategory.fitness:
        return 'Fitness';
      case HabitCategory.custom:
        return 'Custom';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitCategory.health:
        return Icons.favorite_rounded;
      case HabitCategory.study:
        return Icons.menu_book_rounded;
      case HabitCategory.fitness:
        return Icons.fitness_center_rounded;
      case HabitCategory.custom:
        return Icons.star_rounded;
    }
  }

  Color get color {
    switch (this) {
      case HabitCategory.health:
        return const Color(0xFFFF6B6B);
      case HabitCategory.study:
        return const Color(0xFF4ECDC4);
      case HabitCategory.fitness:
        return const Color(0xFFFFE66D);
      case HabitCategory.custom:
        return const Color(0xFF95E1D3);
    }
  }

  String get defaultEmoji {
    switch (this) {
      case HabitCategory.health:
        return '❤️';
      case HabitCategory.study:
        return '📚';
      case HabitCategory.fitness:
        return '💪';
      case HabitCategory.custom:
        return '⭐';
    }
  }
}

enum FrequencyType {
  daily,
  specificDays,
  timesPerWeek;

  String get displayName {
    switch (this) {
      case FrequencyType.daily:
        return 'Every Day';
      case FrequencyType.specificDays:
        return 'Specific Days';
      case FrequencyType.timesPerWeek:
        return 'Times Per Week';
    }
  }
}

class HabitFrequency {
  final FrequencyType type;
  final List<int>? specificDays; // 1=Mon, 7=Sun
  final int? timesPerWeek;

  HabitFrequency({
    required this.type,
    this.specificDays,
    this.timesPerWeek,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'specificDays': specificDays,
      'timesPerWeek': timesPerWeek,
    };
  }

  factory HabitFrequency.fromMap(Map<String, dynamic> map) {
    return HabitFrequency(
      type: FrequencyType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => FrequencyType.daily,
      ),
      specificDays: map['specificDays'] != null
          ? List<int>.from(map['specificDays'])
          : null,
      timesPerWeek: map['timesPerWeek'],
    );
  }

  bool isScheduledForDay(DateTime date) {
    switch (type) {
      case FrequencyType.daily:
        return true;
      case FrequencyType.specificDays:
        return specificDays?.contains(date.weekday) ?? false;
      case FrequencyType.timesPerWeek:
        // For "X times per week", always show it — tracking is flexible
        return true;
    }
  }

  HabitFrequency copyWith({
    FrequencyType? type,
    List<int>? specificDays,
    int? timesPerWeek,
  }) {
    return HabitFrequency(
      type: type ?? this.type,
      specificDays: specificDays ?? this.specificDays,
      timesPerWeek: timesPerWeek ?? this.timesPerWeek,
    );
  }
}

class HabitModel {
  final String id;
  final String title;
  final String? description;
  final String? iconEmoji;
  final HabitCategory category;
  final HabitFrequency frequency;
  final TimeOfDay? reminderTime;
  final DateTime createdAt;
  final String? timezone;
  final DateTime? startDate;
  final bool isArchived;
  final int sortOrder;

  HabitModel({
    required this.id,
    required this.title,
    this.description,
    this.iconEmoji,
    required this.category,
    required this.frequency,
    this.reminderTime,
    required this.createdAt,
    this.timezone,
    this.startDate,
    this.isArchived = false,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconEmoji': iconEmoji,
      'category': category.name,
      'frequency': frequency.toMap(),
      'reminderTime': reminderTime != null
          ? {'hour': reminderTime!.hour, 'minute': reminderTime!.minute}
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'timezone': timezone,
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'isArchived': isArchived,
      'sortOrder': sortOrder,
    };
  }

  factory HabitModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return HabitModel(
      id: docId ?? map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'],
      iconEmoji: map['iconEmoji'],
      category: HabitCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => HabitCategory.custom,
      ),
      frequency: map['frequency'] != null
          ? HabitFrequency.fromMap(Map<String, dynamic>.from(map['frequency']))
          : HabitFrequency(type: FrequencyType.daily),
      reminderTime: map['reminderTime'] != null
          ? TimeOfDay(
              hour: map['reminderTime']['hour'] ?? 9,
              minute: map['reminderTime']['minute'] ?? 0,
            )
          : null,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      timezone: map['timezone'],
      startDate: map['startDate'] != null
          ? (map['startDate'] as Timestamp).toDate()
          : null,
      isArchived: map['isArchived'] ?? false,
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  HabitModel copyWith({
    String? id,
    String? title,
    String? description,
    String? iconEmoji,
    HabitCategory? category,
    HabitFrequency? frequency,
    TimeOfDay? reminderTime,
    DateTime? createdAt,
    String? timezone,
    DateTime? startDate,
    bool? isArchived,
    int? sortOrder,
    bool clearReminder = false,
    bool clearDescription = false,
    bool clearEmoji = false,
  }) {
    return HabitModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      iconEmoji: clearEmoji ? null : (iconEmoji ?? this.iconEmoji),
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      createdAt: createdAt ?? this.createdAt,
      timezone: timezone ?? this.timezone,
      startDate: startDate ?? this.startDate,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
