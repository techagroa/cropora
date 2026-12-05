import 'package:firebase_core/firebase_core.dart';

class FirebaseAuthErrorMessage {
  static String fromException(FirebaseException exception) {
    return switch (exception.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account was found for that email.',
      'wrong-password' ||
      'invalid-credential' => 'The email or password is incorrect.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' => 'Choose a stronger password (at least 6 characters).',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled for this Firebase project.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'Check your internet connection and try again.',
      'no-app' =>
        'Firebase is not configured. Follow the Firebase setup instructions.',
      _ => exception.message ?? 'Authentication failed. Please try again.',
    };
  }
}
