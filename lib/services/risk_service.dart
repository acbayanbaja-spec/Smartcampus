import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/risk_analysis.dart';
import 'attendance_service.dart';
import 'quiz_service.dart';

class RiskService {
  RiskService(this._firestore, this._attendance, this._quiz);

  final FirebaseFirestore _firestore;
  final AttendanceService _attendance;
  final QuizService _quiz;

  DocumentReference<Map<String, dynamic>> _riskDoc(String userId) =>
      _firestore.collection('riskAnalysis').doc(userId);

  Stream<RiskAnalysis?> watchRisk(String userId) {
    return _riskDoc(userId).snapshots().map((s) {
      if (!s.exists || s.data() == null) return null;
      return RiskAnalysis.fromDoc(s);
    });
  }

  Future<RiskAnalysis> recalculateForStudent({
    required String userId,
    required List<String> enrolledClassIds,
  }) async {
    final avg = await _quiz.averageScore(userId);
    final present = await _attendance.countPresentForStudentAcrossClasses(
      userId,
      enrolledClassIds,
    );
    final expected = await _attendance.sumExpectedSessions(enrolledClassIds);
    final denom = expected <= 0 ? 1 : expected;
    final attendanceRate = (present / denom) * 100.0;

    final atRisk = attendanceRate < 75 || avg < 60;
    RiskLevel level;
    if (!atRisk) {
      level = RiskLevel.low;
    } else if (attendanceRate < 60 || avg < 50) {
      level = RiskLevel.high;
    } else {
      level = RiskLevel.medium;
    }

    final notes = !atRisk
        ? 'On track.'
        : 'Attendance or quiz performance needs attention.';

    final analysis = RiskAnalysis(
      userId: userId,
      riskLevel: level,
      attendanceRate: attendanceRate.clamp(0, 100),
      scoreAverage: avg.clamp(0, 100),
      updatedAt: DateTime.now(),
      notes: notes,
    );

    await _riskDoc(userId).set({
      'riskLevel': riskToString(level),
      'attendanceRate': analysis.attendanceRate,
      'scoreAverage': analysis.scoreAverage,
      'notes': notes,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _maybeWriteAlert(userId, level, attendanceRate, avg);
    return analysis;
  }

  Future<void> _maybeWriteAlert(
    String userId,
    RiskLevel level,
    double attendance,
    double avg,
  ) async {
    if (level == RiskLevel.low) return;
    final id = _firestore.collection('users').doc(userId).collection('notifications').doc().id;
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc(id)
        .set({
      'type': level == RiskLevel.high ? 'risk_high' : 'risk_medium',
      'title': level == RiskLevel.high ? 'High academic risk' : 'Academic risk alert',
      'body':
          'Attendance ${attendance.toStringAsFixed(0)}%, quiz avg ${avg.toStringAsFixed(0)}%.',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
