import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.description,
    required this.status,
    required this.paidAt,
    required this.createdAt,
  });

  final String id;
  final double amount;
  final String description;
  final String status;
  final DateTime? paidAt;
  final DateTime createdAt;

  factory PaymentRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    DateTime? paid;
    final pts = d['paidAt'];
    if (pts is Timestamp) paid = pts.toDate();
    DateTime created = DateTime.now();
    final cts = d['createdAt'];
    if (cts is Timestamp) created = cts.toDate();
    return PaymentRecord(
      id: doc.id,
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      description: (d['description'] as String?) ?? '',
      status: (d['status'] as String?) ?? 'unpaid',
      paidAt: paid,
      createdAt: created,
    );
  }
}

class TuitionSummary {
  const TuitionSummary({
    required this.balanceDue,
    required this.currency,
  });

  final double balanceDue;
  final String currency;
}
