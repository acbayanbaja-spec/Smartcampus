import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/oauth_config.dart';
import '../models/app_user.dart';

class AuthService {
  AuthService(this._auth, this._firestore)
      : _google = GoogleSignIn(
          scopes: const ['email', 'profile'],
          clientId: kIsWeb && kGoogleWebClientId.isNotEmpty ? kGoogleWebClientId : null,
        );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _google;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Returns `null` when the user closes the Google account picker.
  Future<UserCredential?> signInWithGoogle() async {
    final account = await _google.signIn();
    if (account == null) return null;

    final ga = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: ga.accessToken,
      idToken: ga.idToken,
    );

    try {
      final cred = await _auth.signInWithCredential(credential);
      final u = cred.user;
      if (u != null) await _ensureUserDoc(u);
      return cred;
    } on FirebaseAuthException {
      await _google.signOut();
      rethrow;
    }
  }

  Future<void> _ensureUserDoc(User u) async {
    final ref = _firestore.collection('users').doc(u.uid);
    final snap = await ref.get();
    if (snap.exists) return;

    final email = u.email ?? '';
    final name = (u.displayName?.trim().isNotEmpty ?? false)
        ? u.displayName!.trim()
        : (email.isNotEmpty ? email.split('@').first : 'User');

    final user = AppUser(
      id: u.uid,
      name: name,
      email: email,
      role: UserRole.student,
      createdAt: DateTime.now(),
      enrolledClassIds: const ['class_cs101'],
      photoUrl: u.photoURL,
    );
    await ref.set(user.toWrite());
  }

  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;
    final user = AppUser(
      id: uid,
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
      enrolledClassIds: role == UserRole.student
          ? const ['class_cs101']
          : const [],
    );
    try {
      await _firestore.collection('users').doc(uid).set(user.toWrite());
    } catch (_) {
      await cred.user?.delete();
      rethrow;
    }
    return cred;
  }

  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }

  Future<void> updateFcmToken(String? token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || token == null) return;
    await _firestore.collection('users').doc(uid).update({'fcmToken': token});
  }
}
