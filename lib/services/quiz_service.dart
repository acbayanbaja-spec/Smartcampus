import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/question_model.dart';

class QuizService {
  QuizService(this._firestore);

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();
  final _rand = Random();

  CollectionReference<Map<String, dynamic>> _questions(String subjectId) =>
      _firestore.collection('questions').doc(subjectId).collection('questions');

  CollectionReference<Map<String, dynamic>> _attempts(String userId) =>
      _firestore.collection('quizzes').doc(userId).collection('attempts');

  Future<List<QuestionModel>> pickQuestions({
    required String subjectId,
    required QuestionDifficulty difficulty,
    required Set<String> excludeIds,
    int count = 5,
  }) async {
    final snap = await _questions(subjectId)
        .where('difficulty', isEqualTo: difficultyToString(difficulty))
        .limit(50)
        .get();
    var pool = snap.docs
        .map((d) => QuestionModel.fromMap(d.id, subjectId, d.data()))
        .where((q) => !excludeIds.contains(q.id))
        .toList();
    pool.shuffle(_rand);
    if (pool.length < count) {
      final snapAll = await _questions(subjectId).limit(80).get();
      final extra = snapAll.docs
          .map((d) => QuestionModel.fromMap(d.id, subjectId, d.data()))
          .where((q) => !excludeIds.contains(q.id) && !pool.any((p) => p.id == q.id))
          .toList();
      extra.shuffle(_rand);
      pool = [...pool, ...extra];
    }
    return pool.take(count).toList();
  }

  Future<QuizAttemptSummary?> latestAttempt(String userId, String subjectId) async {
    final q = await _attempts(userId)
        .where('subjectId', isEqualTo: subjectId)
        .orderBy('completedAt', descending: true)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    final d = q.docs.first.data();
    return QuizAttemptSummary(
      score: (d['score'] as num?)?.toDouble() ?? 0,
      difficulty: difficultyFromString(d['difficulty'] as String?),
    );
  }

  Future<String> saveAttempt({
    required String userId,
    required String subjectId,
    required double scorePercent,
    required QuestionDifficulty difficulty,
    required List<Map<String, dynamic>> answers,
  }) async {
    final id = _uuid.v4();
    await _attempts(userId).doc(id).set({
      'userId': userId,
      'subjectId': subjectId,
      'score': scorePercent,
      'difficulty': difficultyToString(difficulty),
      'answers': answers,
      'completedAt': FieldValue.serverTimestamp(),
    });
    return id;
  }

  Stream<List<Map<String, dynamic>>> attemptsStream(String userId) {
    return _attempts(userId)
        .orderBy('completedAt', descending: true)
        .limit(30)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<double> averageScore(String userId) async {
    final q = await _attempts(userId).orderBy('completedAt', descending: true).limit(15).get();
    if (q.docs.isEmpty) return 75;
    var sum = 0.0;
    for (final d in q.docs) {
      sum += (d.data()['score'] as num?)?.toDouble() ?? 0;
    }
    return sum / q.docs.length;
  }
}

class QuizAttemptSummary {
  QuizAttemptSummary({required this.score, required this.difficulty});

  final double score;
  final QuestionDifficulty difficulty;
}

QuestionDifficulty nextDifficulty({
  required double scorePercent,
  required QuestionDifficulty current,
}) {
  if (scorePercent >= 80) {
    switch (current) {
      case QuestionDifficulty.easy:
        return QuestionDifficulty.medium;
      case QuestionDifficulty.medium:
        return QuestionDifficulty.hard;
      case QuestionDifficulty.hard:
        return QuestionDifficulty.hard;
    }
  }
  if (scorePercent >= 50) {
    return QuestionDifficulty.medium;
  }
  return QuestionDifficulty.easy;
}
