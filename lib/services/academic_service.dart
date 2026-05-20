import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/academic_models.dart';
import '../models/attendance_models.dart';

class AcademicService {
  AcademicService(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<SubjectModel>> subjectsStream() {
    return _firestore
        .collection('subjects')
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map(SubjectModel.fromDoc).toList());
  }

  Stream<List<ScheduleEntry>> scheduleStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('schedule')
        .orderBy('weekday')
        .snapshots()
        .map((s) => s.docs.map(ScheduleEntry.fromDoc).toList());
  }

  Stream<List<GradeRecord>> gradesStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('grades')
        .orderBy('term', descending: true)
        .snapshots()
        .map((s) => s.docs.map(GradeRecord.fromDoc).toList());
  }

  Future<List<AttendanceLog>> attendanceHistory(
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
          .limit(50)
          .get();
      out.addAll(q.docs.map(AttendanceLog.fromDoc));
    }
    out.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return out.take(100).toList();
  }
}
