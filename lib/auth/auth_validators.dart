// Validation for the sign-up and login forms.
//
// Kept apart from the widgets so every rule can be unit tested without
// building a screen.

String? validateEmail(String? value) {
  final String email = (value ?? '').trim();
  if (email.isEmpty) return 'Please enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  final String password = value ?? '';
  if (password.isEmpty) return 'Please enter a password';
  if (password.length < 6) {
    return 'Password must be at least 6 characters';
  }
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  final String confirm = value ?? '';
  if (confirm.isEmpty) return 'Please confirm your password';
  if (confirm != password) return 'Passwords do not match';
  return null;
}

/// Turns a FirebaseAuthException code into something a guest can read.
String describeAuthError(String code) {
  switch (code) {
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'email-already-in-use':
      return 'That email already has an account. Try logging in.';
    case 'weak-password':
      return 'Pick a longer password, at least 6 characters.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email or password is wrong.';
    case 'network-request-failed':
      return 'No connection. Check your network and try again.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    default:
      return 'Sign in failed. Please try again.';
  }
}
