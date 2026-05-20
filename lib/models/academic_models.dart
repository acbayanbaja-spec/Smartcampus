import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.code,
  });

  final String id;
  final String name;
  final String code;

  factory SubjectModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return SubjectModel(
      id: doc.id,
      name: (d['name'] as String?) ?? 'Subject',
      code: (d['code'] as String?) ?? '',
    );
  }
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.weekday,
    required this.start,
    required this.end,
    required this.room,
  });

  final String id;
  final String subjectId;
  final String title;
  final int weekday;
  final String start;
  final String end;
  final String room;

  factory ScheduleEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ScheduleEntry(
      id: doc.id,
      subjectId: (d['subjectId'] as String?) ?? '',
      title: (d['title'] as String?) ?? '',
      weekday: (d['weekday'] as num?)?.toInt() ?? 1,
      start: (d['start'] as String?) ?? '',
      end: (d['end'] as String?) ?? '',
      room: (d['room'] as String?) ?? '',
    );
  }
}

class GradeRecord {
  const GradeRecord({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.score,
    required this.maxScore,
    required this.term,
  });

  final String id;
  final String subjectId;
  final String subjectName;
  final double score;
  final double maxScore;
  final String term;

  factory GradeRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return GradeRecord(
      id: doc.id,
      subjectId: (d['subjectId'] as String?) ?? '',
      subjectName: (d['subjectName'] as String?) ?? '',
      score: (d['score'] as num?)?.toDouble() ?? 0,
      maxScore: (d['maxScore'] as num?)?.toDouble() ?? 100,
      term: (d['term'] as String?) ?? '',
    );
  }
}
