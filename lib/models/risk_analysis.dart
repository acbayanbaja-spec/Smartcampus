import 'package:cloud_firestore/cloud_firestore.dart';

enum RiskLevel { low, medium, high }

RiskLevel riskFromString(String? v) {
  switch (v) {
    case 'high':
      return RiskLevel.high;
    case 'medium':
      return RiskLevel.medium;
    case 'low':
    default:
      return RiskLevel.low;
  }
}

String riskToString(RiskLevel r) {
  switch (r) {
    case RiskLevel.high:
      return 'high';
    case RiskLevel.medium:
      return 'medium';
    case RiskLevel.low:
      return 'low';
  }
}

class RiskAnalysis {
  const RiskAnalysis({
    required this.userId,
    required this.riskLevel,
    required this.attendanceRate,
    required this.scoreAverage,
    required this.updatedAt,
    this.notes,
  });

  final String userId;
  final RiskLevel riskLevel;
  final double attendanceRate;
  final double scoreAverage;
  final DateTime updatedAt;
  final String? notes;

  factory RiskAnalysis.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['updatedAt'];
    DateTime at;
    if (ts is Timestamp) {
      at = ts.toDate();
    } else {
      at = DateTime.now();
    }
    return RiskAnalysis(
      userId: doc.id,
      riskLevel: riskFromString(d['riskLevel'] as String?),
      attendanceRate: (d['attendanceRate'] as num?)?.toDouble() ?? 0,
      scoreAverage: (d['scoreAverage'] as num?)?.toDouble() ?? 0,
      updatedAt: at,
      notes: d['notes'] as String?,
    );
  }
}
