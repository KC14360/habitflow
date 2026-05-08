import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/habit_model.dart';
import '../models/completion_model.dart';

class FirestoreService {
  FirebaseFirestore? _dbInstance;
  bool _available = true;

  FirebaseFirestore get _db {
    if (_dbInstance == null) {
      try {
        _dbInstance = FirebaseFirestore.instance;
      } catch (e) {
        _available = false;
        debugPrint('Firestore not available: $e');
        rethrow;
      }
    }
    return _dbInstance!;
  }

  bool get isAvailable => _available;

  // ========================
  // USER OPERATIONS
  // ========================

  /// Create or update user profile
  Future<void> setUserProfile(UserModel user) async {
    if (!_available) return;
    await _db.collection('users').doc(user.uid).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }

  /// Get user profile
  Future<UserModel?> getUserProfile(String uid) async {
    if (!_available) return null;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
    } catch (e) {
      _available = false;
      debugPrint('Firestore getUserProfile error: $e');
    }
    return null;
  }

  /// Stream user profile
  Stream<UserModel?> streamUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  /// Update user XP and level
  Future<void> updateUserXp(String uid, int xp, int level) async {
    if (!_available) return;
    await _db.collection('users').doc(uid).update({
      'xp': xp,
      'level': level,
    });
  }

  /// Update user badges
  Future<void> updateUserBadges(String uid, List<String> badges) async {
    if (!_available) return;
    await _db.collection('users').doc(uid).update({
      'unlockedBadges': badges,
    });
  }

  /// Update subscription status
  Future<void> updateSubscription(
      String uid, bool isPremium, String plan) async {
    if (!_available) return;
    await _db.collection('users').doc(uid).update({
      'isPremium': isPremium,
      'subscriptionPlan': plan,
    });
  }

  /// Mark onboarding complete
  Future<void> markOnboardingComplete(String uid) async {
    if (!_available) return;
    await _db.collection('users').doc(uid).update({
      'onboardingComplete': true,
    });
  }

  // ========================
  // HABIT OPERATIONS
  // ========================

  /// Add a new habit
  Future<void> addHabit(String uid, HabitModel habit) async {
    if (!_available) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habit.id)
        .set(habit.toMap());
  }

  /// Update an existing habit
  Future<void> updateHabit(String uid, HabitModel habit) async {
    if (!_available) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habit.id)
        .update(habit.toMap());
  }

  /// Delete a habit and its completions
  Future<void> deleteHabit(String uid, String habitId) async {
    if (!_available) return;
    final habitRef =
        _db.collection('users').doc(uid).collection('habits').doc(habitId);

    // Delete all completions
    final completions = await habitRef.collection('completions').get();
    final batch = _db.batch();
    for (final doc in completions.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(habitRef);
    await batch.commit();
  }

  /// Stream all habits for a user
  Stream<List<HabitModel>> streamHabits(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .where('isArchived', isEqualTo: false)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HabitModel.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  /// Get all habits (one-time)
  Future<List<HabitModel>> getHabits(String uid) async {
    if (!_available) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .where('isArchived', isEqualTo: false)
        .orderBy('sortOrder')
        .get();
    return snapshot.docs
        .map((doc) => HabitModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Get habit count
  Future<int> getHabitCount(String uid) async {
    if (!_available) return 0;
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .where('isArchived', isEqualTo: false)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ========================
  // COMPLETION OPERATIONS
  // ========================

  /// Toggle completion for a habit on a specific date
  Future<void> setCompletion(
      String uid, String habitId, CompletionModel completion) async {
    if (!_available) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habitId)
        .collection('completions')
        .doc(completion.date)
        .set(completion.toMap());
  }

  /// Remove completion (undo)
  Future<void> removeCompletion(
      String uid, String habitId, String date) async {
    if (!_available) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habitId)
        .collection('completions')
        .doc(date)
        .delete();
  }

  /// Get completions for a habit within a date range
  Future<List<CompletionModel>> getCompletions(
    String uid,
    String habitId, {
    String? startDate,
    String? endDate,
  }) async {
    if (!_available) return [];
    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habitId)
        .collection('completions');

    if (startDate != null) {
      query = query.where(FieldPath.documentId, isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where(FieldPath.documentId, isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => CompletionModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Stream completions for a habit
  Stream<List<CompletionModel>> streamCompletions(
      String uid, String habitId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habitId)
        .collection('completions')
        .orderBy(FieldPath.documentId, descending: true)
        .limit(90) // Last 90 days
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CompletionModel.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  /// Get all completions for all habits on a specific date
  Future<Map<String, bool>> getCompletionsForDate(
      String uid, List<String> habitIds, String date) async {
    if (!_available) return {};
    final Map<String, bool> result = {};

    // Use parallel fetches for efficiency
    final futures = habitIds.map((habitId) async {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .collection('habits')
          .doc(habitId)
          .collection('completions')
          .doc(date)
          .get();
      result[habitId] = doc.exists && (doc.data()?['completed'] ?? false);
    });

    await Future.wait(futures);
    return result;
  }

  /// Batch set completions (for offline sync)
  Future<void> batchSetCompletions(
      String uid, Map<String, List<CompletionModel>> completionsMap) async {
    if (!_available) return;
    final batch = _db.batch();

    completionsMap.forEach((habitId, completions) {
      for (final completion in completions) {
        final ref = _db
            .collection('users')
            .doc(uid)
            .collection('habits')
            .doc(habitId)
            .collection('completions')
            .doc(completion.date);
        batch.set(ref, completion.toMap());
      }
    });

    await batch.commit();
  }
}
