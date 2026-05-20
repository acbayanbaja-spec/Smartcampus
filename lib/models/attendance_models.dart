import 'package:cloud_firestore/cloud_firestore.dart';

class QrClassSession {
  const QrClassSession({
    required this.id,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    required this.token,
    required this.startsAt,
    required this.endsAt,
    required this.createdAt,
  });

  final String id;
  final String classId;
  final String subjectId;
  final String teacherId;
  final String token;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime createdAt;

  bool isActiveAt(DateTime now) {
    return !now.isBefore(startsAt) && !now.isAfter(endsAt);
  }

  factory QrClassSession.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    DateTime parseTs(dynamic v, DateTime fallback) {
      if (v is Timestamp) return v.toDate();
      return fallback;
    }

    final now = DateTime.now();
    return QrClassSession(
      id: doc.id,
      classId: (d['classId'] as String?) ?? '',
      subjectId: (d['subjectId'] as String?) ?? '',
      teacherId: (d['teacherId'] as String?) ?? '',
      token: (d['token'] as String?) ?? '',
      startsAt: parseTs(d['startsAt'], now.subtract(const Duration(minutes: 1))),
      endsAt: parseTs(d['endsAt'], now.add(const Duration(minutes: 30))),
      createdAt: parseTs(d['createdAt'], now),
    );
  }
}

class AttendanceLog {
  const AttendanceLog({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.sessionId,
    required this.timestamp,
    required this.status,
  });

  final String id;
  final String classId;
  final String studentId;
  final String sessionId;
  final DateTime timestamp;
  final String status;

  factory AttendanceLog.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['timestamp'];
    DateTime at = DateTime.now();
    if (ts is Timestamp) at = ts.toDate();
    return AttendanceLog(
      id: doc.id,
      classId: (d['classId'] as String?) ?? '',
      studentId: (d['studentId'] as String?) ?? '',
      sessionId: (d['sessionId'] as String?) ?? '',
      timestamp: at,
      status: (d['status'] as String?) ?? 'present',
    );
  }
}
