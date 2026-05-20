import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['createdAt'];
    DateTime at = DateTime.now();
    if (ts is Timestamp) at = ts.toDate();
    return AppNotification(
      id: doc.id,
      type: (d['type'] as String?) ?? 'info',
      title: (d['title'] as String?) ?? '',
      body: (d['body'] as String?) ?? '',
      read: (d['read'] as bool?) ?? false,
      createdAt: at,
    );
  }
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  factory Announcement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['createdAt'];
    DateTime at = DateTime.now();
    if (ts is Timestamp) at = ts.toDate();
    return Announcement(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      body: (d['body'] as String?) ?? '',
      createdAt: at,
    );
  }
}
