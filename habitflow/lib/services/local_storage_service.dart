import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('LocalStorageService not initialized. Call initialize() first.');
    }
    return _prefs!;
  }

  // ========================
  // THEME
  // ========================

  bool get isDarkMode => prefs.getBool('isDarkMode') ?? false;
  Future<void> setDarkMode(bool value) => prefs.setBool('isDarkMode', value);

  // ========================
  // ONBOARDING
  // ========================

  bool get hasSeenOnboarding => prefs.getBool('hasSeenOnboarding') ?? false;
  Future<void> setHasSeenOnboarding(bool value) =>
      prefs.setBool('hasSeenOnboarding', value);

  // ========================
  // OFFLINE COMPLETIONS QUEUE
  // ========================

  /// Store pending completions for offline sync
  Future<void> addPendingCompletion(Map<String, dynamic> completion) async {
    final pending = getPendingCompletions();
    pending.add(completion);
    await prefs.setString('pendingCompletions', jsonEncode(pending));
  }

  List<Map<String, dynamic>> getPendingCompletions() {
    final raw = prefs.getString('pendingCompletions');
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> clearPendingCompletions() async {
    await prefs.remove('pendingCompletions');
  }

  // ========================
  // CACHED DATA
  // ========================

  Future<void> cacheHabits(String json) async {
    await prefs.setString('cachedHabits', json);
  }

  String? getCachedHabits() {
    return prefs.getString('cachedHabits');
  }

  // ========================
  // NOTIFICATIONS
  // ========================

  bool get notificationsEnabled =>
      prefs.getBool('notificationsEnabled') ?? true;
  Future<void> setNotificationsEnabled(bool value) =>
      prefs.setBool('notificationsEnabled', value);

  // ========================
  // LAST ACTIVE DATE (for re-engagement)
  // ========================

  String? get lastActiveDate => prefs.getString('lastActiveDate');
  Future<void> setLastActiveDate(String date) =>
      prefs.setString('lastActiveDate', date);
}
