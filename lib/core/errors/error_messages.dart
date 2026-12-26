import 'package:firebase_core/firebase_core.dart';

const _genericMessage = 'Something went wrong. Please try again.';

/// The same error that Firebase reports without a connection.
final noConnection = FirebaseException(plugin: 'app', code: 'unavailable');

/// Turns an exception from Firebase into a sentence a shopper can act on.
///
/// Unknown errors get a generic message, so raw exception text never reaches
/// the screen.
String friendlyErrorMessage(Object error) {
  if (error is! FirebaseException) return _genericMessage;

  return switch (error.code) {
    // Firebase reports a wrong email and a wrong password the same way when
    // email enumeration protection is on, so the wording covers both.
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'The email or password is incorrect.',
    'invalid-email' => 'Please enter a valid email address.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'Please choose a stronger password.',
    'user-disabled' => 'This account has been disabled.',
    'too-many-requests' => 'Too many attempts. Please wait and try again.',
    'network-request-failed' ||
    'unavailable' => 'No connection. Check your internet and try again.',
    'permission-denied' => 'You do not have access to this information.',
    _ => _genericMessage,
  };
}
