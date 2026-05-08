import 'package:cloud_firestore/cloud_firestore.dart';

class CompletionModel {
  final String date; // YYYY-MM-DD
  final bool completed;
  final DateTime timestamp;
  final int xpEarned;

  CompletionModel({
    required this.date,
    this.completed = true,
    required this.timestamp,
    this.xpEarned = 10,
  });

  Map<String, dynamic> toMap() {
    return {
      'completed': completed,
      'timestamp': Timestamp.fromDate(timestamp),
      'xpEarned': xpEarned,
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
    );
  }
}
