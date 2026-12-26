/// `5999` becomes `$59.99`, and `1234500` becomes `$12,345.00`.
String formatPrice(int cents) {
  final whole = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
  return '\$$whole.${(cents % 100).toString().padLeft(2, '0')}';
}

/// A price without the cents when there are none: `$60`, but `$59.99`.
String formatShortPrice(int cents) =>
    cents % 100 == 0 ? formatPrice(cents).split('.').first : formatPrice(cents);

/// `1 item`, `3 items`.
String countOf(int count, String noun) =>
    '$count $noun${count == 1 ? '' : 's'}';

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

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Please enter your name';
  if (name.length > 100) return 'Please use a shorter name';
  return null;
}
