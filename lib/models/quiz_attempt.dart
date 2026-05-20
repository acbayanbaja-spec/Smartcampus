import 'package:cloud_firestore/cloud_firestore.dart';

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.score,
    required this.difficulty,
    required this.answers,
    required this.completedAt,
  });

  final String id;
  final String userId;
  final String subjectId;
  final double score;
  final String difficulty;
  final List<Map<String, dynamic>> answers;
  final DateTime completedAt;

  factory QuizAttempt.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['completedAt'];
    DateTime at;
    if (ts is Timestamp) {
      at = ts.toDate();
    } else {
      at = DateTime.now();
    }
    final ans = d['answers'];
    return QuizAttempt(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      subjectId: (d['subjectId'] as String?) ?? '',
      score: (d['score'] as num?)?.toDouble() ?? 0,
      difficulty: (d['difficulty'] as String?) ?? 'easy',
      answers: ans is List
          ? ans.map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : const [],
      completedAt: at,
    );
  }
}
