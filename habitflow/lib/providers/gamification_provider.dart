import 'package:flutter/material.dart';
import '../models/badge_model.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class GamificationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  String? _userId;
  int _xp = 0;
  int _level = 1;
  List<String> _unlockedBadgeIds = [];

  int get xp => _xp;
  int get level => _level;
  double get levelProgress => Helpers.calculateLevelProgress(_xp);
  int get xpForNextLevel => AppConstants.xpPerLevel - (_xp % AppConstants.xpPerLevel);
  List<String> get unlockedBadgeIds => _unlockedBadgeIds;

  List<AppBadge> get allBadges {
    return AppBadges.all.map((b) => b.copyWith(isUnlocked: _unlockedBadgeIds.contains(b.id))).toList();
  }

  List<AppBadge> get unlockedBadges => allBadges.where((b) => b.isUnlocked).toList();
  List<AppBadge> get lockedBadges => allBadges.where((b) => !b.isUnlocked).toList();

  void setUser(String userId, int xp, int level, List<String> badges) {
    _userId = userId;
    _xp = xp;
    _level = level;
    _unlockedBadgeIds = List.from(badges);
    notifyListeners();
  }

  Future<void> addXp(int amount) async {
    if (_userId == null) return;
    _xp += amount;
    final newLevel = Helpers.calculateLevel(_xp);
    _level = newLevel;
    if (_userId != 'guest') await _firestoreService.updateUserXp(_userId!, _xp, _level);
    notifyListeners();
  }

  Future<void> removeXp(int amount) async {
    if (_userId == null) return;
    _xp = (_xp - amount).clamp(0, _xp);
    _level = Helpers.calculateLevel(_xp);
    if (_userId != 'guest') await _firestoreService.updateUserXp(_userId!, _xp, _level);
    notifyListeners();
  }

  Future<List<AppBadge>> checkAndUnlockBadges({
    required int longestStreak,
    required int totalCompletions,
    required int habitCount,
  }) async {
    if (_userId == null) return [];
    final newlyUnlocked = <AppBadge>[];

    for (final badge in AppBadges.all) {
      if (_unlockedBadgeIds.contains(badge.id)) continue;
      bool shouldUnlock = false;
      switch (badge.requirementType) {
        case 'streak': shouldUnlock = longestStreak >= badge.requirement; break;
        case 'total': shouldUnlock = totalCompletions >= badge.requirement; break;
        case 'habits': shouldUnlock = habitCount >= badge.requirement; break;
      }
      if (shouldUnlock) {
        _unlockedBadgeIds.add(badge.id);
        newlyUnlocked.add(badge.copyWith(isUnlocked: true));
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      if (_userId != 'guest') await _firestoreService.updateUserBadges(_userId!, _unlockedBadgeIds);
      notifyListeners();
    }
    return newlyUnlocked;
  }
}
