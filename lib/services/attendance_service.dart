import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/attendance_models.dart';

/// Smart QR sessions live in `class_sessions/{sessionId}`.
class QrSessionService {
  QrSessionService(this._firestore);

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('class_sessions');

  Future<QrClassSession> createSession({
    required String classId,
    required String subjectId,
    required String teacherId,
    Duration window = const Duration(minutes: 20),
  }) async {
    final id = _uuid.v4();
    final token = _uuid.v4();
    final now = DateTime.now();
    final ends = now.add(window);
    final batch = _firestore.batch();
    batch.set(_col.doc(id), {
      'classId': classId,
      'subjectId': subjectId,
      'teacherId': teacherId,
      'token': token,
      'startsAt': Timestamp.fromDate(now),
      'endsAt': Timestamp.fromDate(ends),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _firestore.collection('class_stats').doc(classId),
      {'totalSessions': FieldValue.increment(1)},
      SetOptions(merge: true),
    );
    await batch.commit();
    final snap = await _col.doc(id).get();
    return QrClassSession.fromDoc(snap);
  }

  Future<QrClassSession?> getSession(String sessionId) async {
    final snap = await _col.doc(sessionId).get();
    if (!snap.exists) return null;
    return QrClassSession.fromDoc(snap);
  }

  String encodeQrPayload(String sessionId, String token) {
    return jsonEncode({'sessionId': sessionId, 'token': token});
  }

  Map<String, String>? decodeQrPayload(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final sid = m['sessionId'] as String?;
      final tok = m['token'] as String?;
      if (sid == null || tok == null) return null;
      return {'sessionId': sid, 'token': tok};
    } catch (_) {
      return null;
    }
  }
}

class AttendanceService {
  AttendanceService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _logDoc(
    String classId,
    String sessionId,
    String studentId,
  ) =>
      _firestore
          .collection('attendance')
          .doc(classId)
          .collection('logs')
          .doc('${sessionId}_$studentId');

  Future<bool> hasCheckedIn({
    required String classId,
    required String sessionId,
    required String studentId,
  }) async {
    final doc = await _logDoc(classId, sessionId, studentId).get();
    return doc.exists;
  }

  Future<void> markPresent({
    required String classId,
    required String sessionId,
    required String studentId,
  }) async {
    await _logDoc(classId, sessionId, studentId).set({
      'studentId': studentId,
      'sessionId': sessionId,
      'classId': classId,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'present',
    });
  }

  Stream<List<AttendanceLog>> logsForClass(String classId) {
    return _firestore
        .collection('attendance')
        .doc(classId)
        .collection('logs')
        .orderBy('timestamp', descending: true)
        .limit(200)
        .snapshots()
        .map((s) => s.docs.map(AttendanceLog.fromDoc).toList());
  }

  Future<List<AttendanceLog>> fetchStudentLogs(
    String studentId,
    List<String> classIds,
  ) async {
    if (classIds.isEmpty) return const [];
    final out = <AttendanceLog>[];
    for (final cid in classIds) {
      final q = await _firestore
          .collection('attendance')
          .doc(cid)
          .collection('logs')
          .where('studentId', isEqualTo: studentId)
          .orderBy('timestamp', descending: true)
          .limit(40)
          .get();
      out.addAll(q.docs.map(AttendanceLog.fromDoc));
    }
    out.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return out.take(120).toList();
  }

  Future<int> countPresentForStudentAcrossClasses(
    String studentId,
    List<String> classIds,
  ) async {
    if (classIds.isEmpty) return 0;
    var n = 0;
    for (final cid in classIds) {
      final q = await _firestore
          .collection('attendance')
          .doc(cid)
          .collection('logs')
          .where('studentId', isEqualTo: studentId)
          .get();
      n += q.docs.length;
    }
    return n;
  }

  Future<int> sumExpectedSessions(List<String> classIds) async {
    if (classIds.isEmpty) return 0;
    var total = 0;
    for (final cid in classIds) {
      final snap =
          await _firestore.collection('class_stats').doc(cid).get();
      final v = snap.data()?['totalSessions'];
      if (v is int) {
        total += v;
      } else if (v is num) {
        total += v.toInt();
      }
    }
    return total;
  }
}
