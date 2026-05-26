import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  AuthService? _authService;
  FirestoreService? _firestoreService;
  bool _firebaseAvailable = false;

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isOnboardingComplete => _userModel?.onboardingComplete ?? false;
  bool get isFirebaseAvailable => _firebaseAvailable;

  AuthProvider() {
    _authService = AuthService();
    _firestoreService = FirestoreService();
    // Verify Firebase is truly initialized — checkAvailability() throws [core/no-app]
    // if Firebase.initializeApp() was never called or failed.
    try {
      _authService!.checkAvailability();
      _firebaseAvailable = true;
      _authService!.authStateChanges.listen(_onAuthStateChanged);
    } catch (e) {
      _firebaseAvailable = false;
      debugPrint('Firebase Auth not available — running in guest mode: $e');
    }
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    if (user != null && _firestoreService != null) {
      _userModel = await _firestoreService!.getUserProfile(user.uid);
    } else {
      _userModel = null;
    }
    notifyListeners();
  }

  Future<bool> signUpWithEmail(String email, String password, String displayName) async {
    if (!_firebaseAvailable || _authService == null) {
      _setError('Firebase is not configured. Please set up Firebase to create an account.');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final credential = await _authService!.signUpWithEmail(email: email, password: password);
      await _authService!.updateDisplayName(displayName);
      final user = UserModel(
        uid: credential.user!.uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );
      await _firestoreService!.setUserProfile(user);
      _userModel = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_sanitizeError(e.toString()));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (!_firebaseAvailable || _authService == null) {
      _setError('Firebase is not configured. Please set up Firebase to sign in.');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      await _authService!.signInWithEmail(email: email, password: password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_sanitizeError(e.toString()));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    if (!_firebaseAvailable || _authService == null) {
      _setError('Firebase is not configured. Please set up Firebase to use Google Sign-In.');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final credential = await _authService!.signInWithGoogle();
      if (credential == null) {
        _setLoading(false);
        return false;
      }
      final existingUser = await _firestoreService!.getUserProfile(credential.user!.uid);
      if (existingUser == null) {
        final user = UserModel(
          uid: credential.user!.uid,
          email: credential.user!.email ?? '',
          displayName: credential.user!.displayName ?? '',
          photoUrl: credential.user!.photoURL,
          createdAt: DateTime.now(),
        );
        await _firestoreService!.setUserProfile(user);
        _userModel = user;
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_sanitizeError(e.toString()));
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    if (_authService != null) {
      await _authService!.signOut();
    }
    _userModel = null;
    _firebaseUser = null;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_firebaseUser == null || _firestoreService == null) return;
    await _firestoreService!.markOnboardingComplete(_firebaseUser!.uid);
    _userModel = _userModel?.copyWith(onboardingComplete: true);
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_firebaseUser != null && _firestoreService != null) {
      _userModel = await _firestoreService!.getUserProfile(_firebaseUser!.uid);
      notifyListeners();
    }
  }

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void _setError(String e) { _error = e; notifyListeners(); }
  void _clearError() { _error = null; }

  /// Strips internal/technical details from error strings shown to users.
  String _sanitizeError(String raw) {
    if (raw.contains('ClientID not set') || raw.contains('clientId') || raw.contains('AssertionError')) {
      return 'Google Sign-In is not configured for this platform.';
    }
    if (raw.contains('[core/no-app]') || raw.contains('Firebase App') || raw.contains('initializeApp')) {
      return 'Firebase is not configured. Please set up Firebase to use this feature.';
    }
    return raw;
  }
}
