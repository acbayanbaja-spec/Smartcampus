import 'package:firebase_auth/firebase_auth.dart';

/// User-readable messages for Firebase Auth / Firestore failures.
String formatFirebaseError(Object error) {
  if (error is FirebaseAuthException) {
    return _formatAuthException(error);
  }
  if (error is FirebaseException) {
    return _firebaseExceptionMessage(error);
  }
  return error.toString();
}

String _formatAuthException(FirebaseAuthException e) {
  final byCode = _authCodeMessage(e.code);
  if (byCode != _authFallback(e.code)) {
    return byCode;
  }
  final raw = e.message?.trim();
  if (raw != null && raw.isNotEmpty && raw.toLowerCase() != 'error') {
    return raw;
  }
  return byCode;
}

String _authFallback(String code) => 'Authentication failed ($code).';

String _authCodeMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'That email is already registered. Try signing in instead.';
    case 'invalid-email':
      return 'That email address does not look valid.';
    case 'wrong-password':
    case 'invalid-credential':
      return 'Incorrect email or password. If you never finished registration, '
          'create an account first. Password must match exactly (check caps lock).';
    case 'user-not-found':
      return 'No account exists for that email. Use “Create an account” first.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'weak-password':
      return 'Password is too weak. Use at least 6 characters (more is better).';
    case 'operation-not-allowed':
      return 'This sign-in method is not enabled in Firebase. Open Authentication → '
          'Sign-in method and enable Email/Password and/or Google for this project.';
    case 'network-request-failed':
      return 'Network error. Check your internet connection and try again.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a few minutes and try again.';
    case 'account-exists-with-different-credential':
      return 'An account already exists for this email using a different sign-in method. '
          'Sign in with email/password first, or use the same method you used before.';
    case 'sign_in_canceled':
    case 'sign_in_cancelled':
      return 'Sign-in was cancelled.';
    case 'invalid-api-key':
      return 'Invalid Firebase API key for this platform. Run flutterfire configure '
          'and include Web (for Chrome) / Android with the correct apps.';
    default:
      return _authFallback(code);
  }
}

String _firebaseExceptionMessage(FirebaseException e) {
  switch (e.code) {
    case 'permission-denied':
      return 'Firestore blocked access (permission denied). '
          'In Firebase Console → Firestore → Rules, allow signed-in users, or deploy '
          'the firestore.rules file in this project: firebase deploy --only firestore:rules';
    case 'unavailable':
      return 'Firebase service is unavailable. Create the Firestore database or '
          'enable Storage / correct project setup in Firebase Console.';
    case 'unauthorized':
      if (e.plugin == 'firebase_storage') {
        return 'Storage access denied. Deploy storage.rules (firebase deploy --only storage) '
            'and ensure Firebase Storage is enabled for this project.';
      }
      return 'Unauthorized (${e.code}).';
    case 'failed-precondition':
      return 'Firestore failed a precondition. Create the database or fix security rules.';
    default:
      final m = e.message?.trim();
      if (m != null && m.isNotEmpty) {
        return '${e.code}: $m';
      }
      return 'Firebase error (${e.code}).';
  }
}
