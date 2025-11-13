bool isValidKuwaitPhone(String input) {
  final trimmed = input.replaceAll(RegExp(r'\s+'), '');
  return RegExp(r'^\d{8}$').hasMatch(trimmed);
}

bool isValidEmail(String input) {
  final trimmed = input.trim();
  return RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$").hasMatch(trimmed);
}
