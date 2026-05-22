import 'dart:math';

class Question {
  final int id;
  final String question;
  final String category;
  final List<String> options;
  final String correctAnswer;

  Question({
    required this.id,
    required this.question,
    required this.category,
    required this.options,
    required this.correctAnswer,
  });

  factory Question.fromTriviaMap(Map<String, dynamic> json, int id) {
    final correct = _decode(json['correct_answer'] as String);
    final incorrect = (json['incorrect_answers'] as List)
        .map((a) => _decode(a as String))
        .toList();
    final options = [correct, ...incorrect];
    options.shuffle(Random());
    return Question(
      id: id,
      question: _decode(json['question'] as String),
      category: json['category'] as String? ?? '',
      options: options,
      correctAnswer: correct,
    );
  }

  static String _decode(String s) {
    return s
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&deg;', '°')
        .replaceAll('&eacute;', 'é')
        .replaceAll('&rsquo;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&mdash;', '—')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ndash;', '–');
  }
}
