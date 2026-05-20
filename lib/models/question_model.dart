enum QuestionDifficulty { easy, medium, hard }

QuestionDifficulty difficultyFromString(String? v) {
  switch (v) {
    case 'medium':
      return QuestionDifficulty.medium;
    case 'hard':
      return QuestionDifficulty.hard;
    case 'easy':
    default:
      return QuestionDifficulty.easy;
  }
}

String difficultyToString(QuestionDifficulty d) {
  switch (d) {
    case QuestionDifficulty.medium:
      return 'medium';
    case QuestionDifficulty.hard:
      return 'hard';
    case QuestionDifficulty.easy:
      return 'easy';
  }
}

class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.subjectId,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
    required this.difficulty,
  });

  final String id;
  final String subjectId;
  final String questionText;
  final List<String> options;
  final String correctAnswer;
  final QuestionDifficulty difficulty;

  factory QuestionModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> m,
  ) {
    final opts = m['options'];
    return QuestionModel(
      id: id,
      subjectId: subjectId,
      questionText: (m['questionText'] as String?) ?? '',
      options: opts is List ? opts.map((e) => '$e').toList() : const [],
      correctAnswer: (m['correctAnswer'] as String?) ?? '',
      difficulty: difficultyFromString(m['difficulty'] as String?),
    );
  }
}
