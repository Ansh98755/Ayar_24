class FaqEntry {
  const FaqEntry({
    required this.question,
    required this.answer,
    this.id,
    this.displayOrder,
  });

  final int? id;
  final String question;
  final String answer;
  final int? displayOrder;

  factory FaqEntry.fromJson(Map<String, dynamic> json) {
    final rawAnswer = (json['Answer'] ?? json['answer'] ?? '').toString();
    final rawQuestion = (json['Question'] ?? json['question'] ?? '').toString();

    return FaqEntry(
      id: _asInt(json['Id'] ?? json['id']),
      displayOrder: _asInt(json['DisplayOrder'] ?? json['displayOrder']),
      question: rawQuestion.trim().isEmpty ? 'FAQ' : rawQuestion.trim(),
      answer: _stripHtml(rawAnswer),
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value');
  }
}

String _stripHtml(String value) {
  var sanitized = value.replaceAll(
    RegExp(r'<br\s*/?>', caseSensitive: false),
    '\n',
  );
  sanitized = sanitized.replaceAll(RegExp(r'<[^>]+>'), '');
  const entities = {
    '&nbsp;': ' ',
    '&amp;': '&',
    '&quot;': '"',
    '&#39;': "'",
    '&lt;': '<',
    '&gt;': '>',
  };
  entities.forEach((key, replacement) {
    sanitized = sanitized.replaceAll(key, replacement);
  });
  sanitized = sanitized.replaceAll('\r', '').replaceAll('\n\n', '\n');
  return sanitized.trim();
}
