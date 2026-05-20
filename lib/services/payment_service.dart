import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/payment_record.dart';

class PaymentService {
  PaymentService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _records(String userId) =>
      _firestore.collection('payments').doc(userId).collection('records');

  DocumentReference<Map<String, dynamic>> _profile(String userId) =>
      _firestore.collection('payments').doc(userId);

  Stream<List<PaymentRecord>> recordsStream(String userId) {
    return _records(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(PaymentRecord.fromDoc).toList());
  }

  Stream<TuitionSummary> tuitionStream(String userId) {
    return _profile(userId).snapshots().map((s) {
      final d = s.data() ?? {};
      final bal = (d['balanceDue'] as num?)?.toDouble() ?? 0;
      final cur = (d['currency'] as String?) ?? 'PHP';
      return TuitionSummary(balanceDue: bal, currency: cur);
    });
  }

  Future<void> seedSampleStatement(String userId) async {
    final doc = _profile(userId);
    final snap = await doc.get();
    if (snap.exists) return;
    await doc.set({
      'balanceDue': 18500,
      'currency': 'PHP',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final batch = _firestore.batch();
    final r1 = _records(userId).doc();
    batch.set(r1, {
      'amount': 5000,
      'description': 'Down payment — Term 1',
      'status': 'paid',
      'paidAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    final r2 = _records(userId).doc();
    batch.set(r2, {
      'amount': 18500,
      'description': 'Tuition — Term 2',
      'status': 'unpaid',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}
