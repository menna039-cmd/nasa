import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  final _auth = FirebaseAuth.instance;

  User? get user => _auth.currentUser;
  Stream<User?> get changes => _auth.userChanges();

  Future<void> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _ensureProfile(result.user!);
  }

  Future<void> signUp(String name, String email, String password) async {
    final result =
        await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = result.user!;
    await _ensureProfile(user, name: name);
    try {
      await user.updateDisplayName(name);
      await user.sendEmailVerification();
    } catch (e) {
      // The account exists; the user can resend from the verify screen.
      debugPrint('Post sign-up step failed: $e');
    }
  }

  Future<void> google() async {
    final provider = GoogleAuthProvider();
    // Browsers need a popup; Android uses the native flow.
    final result = kIsWeb
        ? await _auth.signInWithPopup(provider)
        : await _auth.signInWithProvider(provider);
    await _ensureProfile(result.user!);
  }

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);
  Future<void> resendVerification() => user!.sendEmailVerification();
  Future<void> reload() => user!.reload();
  Future<void> logout() => _auth.signOut();

  /// Creates users/{uid}. A Firestore failure must not block signing in.
  Future<void> _ensureProfile(User user, {String? name}) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name ?? user.displayName ?? '',
        'email': user.email,
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('Profile save failed: $e');
    }
  }
}
