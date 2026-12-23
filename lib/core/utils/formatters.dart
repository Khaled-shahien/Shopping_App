String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Please enter your email';
  if (!_emailPattern.hasMatch(email)) return 'Please enter a valid email';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Please enter your password';
  if (password.length < 6) return 'Password must be at least 6 characters';
  return null;
}
