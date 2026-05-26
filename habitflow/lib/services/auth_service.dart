import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  FirebaseAuth? _authInstance;
  bool _available = true;

  FirebaseAuth get _auth {
    if (_authInstance == null) {
      try {
        _authInstance = FirebaseAuth.instance;
      } catch (e) {
        _available = false;
        debugPrint('FirebaseAuth not available: $e');
        rethrow;
      }
    }
    return _authInstance!;
  }

  bool get isAvailable => _available;

  /// Probes FirebaseAuth.instance — throws [core/no-app] if Firebase is not initialized.
  void checkAvailability() {
    _authInstance = FirebaseAuth.instance; // throws if Firebase not initialized
    _available = true;
  }

  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (e) {
      _available = false;
      return const Stream.empty();
    }
  }

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (e) {
      return null;
    }
  }

  Future<UserCredential> signUpWithEmail({required String email, required String password}) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<UserCredential> signInWithEmail({required String email, required String password}) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      final idToken = googleUser.authentication.idToken;
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } on AssertionError {
      throw 'Google Sign-In is not configured. Please set up Firebase for your platform.';
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('ClientID not set') || msg.contains('clientId')) {
        throw 'Google Sign-In is not configured. Please set up Firebase for your platform.';
      }
      throw 'Google Sign-In failed: $msg';
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> updateDisplayName(String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name);
    } catch (_) {}
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password': return 'The password provided is too weak.';
      case 'email-already-in-use': return 'An account already exists for that email.';
      case 'invalid-email': return 'The email address is not valid.';
      case 'user-not-found': return 'No user found for that email.';
      case 'wrong-password': return 'Wrong password provided.';
      case 'user-disabled': return 'This account has been disabled.';
      case 'too-many-requests': return 'Too many requests. Please try again later.';
      case 'invalid-credential': return 'Invalid email or password.';
      default: return 'Authentication error: ${e.message}';
    }
  }
}
