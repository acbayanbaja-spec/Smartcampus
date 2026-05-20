import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_models.dart';

class InboxService {
  InboxService(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<AppNotification>> userNotifications(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(AppNotification.fromDoc).toList());
  }

  Stream<List<Announcement>> announcements() {
    return _firestore
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((s) => s.docs.map(Announcement.fromDoc).toList());
  }

  Future<void> markRead(String userId, String notifId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc(notifId)
        .update({'read': true});
  }

  Future<void> postAnnouncement({required String title, required String body}) async {
    await _firestore.collection('announcements').add({
      'title': title,
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
