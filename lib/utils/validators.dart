bool isValidKuwaitPhone(String input) {
  return isValidPhone(input, minLength: 8, maxLength: 8);
}

bool isValidPhone(String input, {int minLength = 6, int maxLength = 15}) {
  final trimmed = input.replaceAll(RegExp(r'\s+'), '');
  return RegExp('^\\d{$minLength,$maxLength}\$').hasMatch(trimmed);
}

bool isValidEmail(String input) {
  final trimmed = input.trim();
  return RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$").hasMatch(trimmed);
}
