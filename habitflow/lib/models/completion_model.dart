import 'package:cloud_firestore/cloud_firestore.dart';

class CompletionModel {
  final String date; // YYYY-MM-DD
  final bool completed;
  final DateTime timestamp;
  final int xpEarned;
  final int? moodRating; // 1-5
  final String? note;
  final String? timezone;

  CompletionModel({
    required this.date,
    this.completed = true,
    required this.timestamp,
    this.xpEarned = 10,
    this.moodRating,
    this.note,
    this.timezone,
  });

  Map<String, dynamic> toMap() {
    return {
      'completed': completed,
      'timestamp': Timestamp.fromDate(timestamp),
      'xpEarned': xpEarned,
      if (moodRating != null) 'moodRating': moodRating,
      if (note != null) 'note': note,
      if (timezone != null) 'timezone': timezone,
    };
  }

  factory CompletionModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CompletionModel(
      date: docId ?? map['date'] ?? '',
      completed: map['completed'] ?? true,
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      xpEarned: map['xpEarned'] ?? 10,
      moodRating: map['moodRating'],
      note: map['note'],
      timezone: map['timezone'],
    );
  }
}
