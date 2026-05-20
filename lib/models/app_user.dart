import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, teacher, admin }

UserRole userRoleFromString(String? v) {
  switch (v) {
    case 'teacher':
      return UserRole.teacher;
    case 'admin':
      return UserRole.admin;
    case 'student':
    default:
      return UserRole.student;
  }
}

String userRoleToString(UserRole r) {
  switch (r) {
    case UserRole.teacher:
      return 'teacher';
    case UserRole.admin:
      return 'admin';
    case UserRole.student:
      return 'student';
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    this.fcmToken,
    this.enrolledClassIds = const [],
    this.photoUrl,
    this.bio,
    this.attachmentUrls = const [],
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;
  final String? fcmToken;
  final List<String> enrolledClassIds;
  final String? photoUrl;
  final String? bio;
  final List<String> attachmentUrls;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['createdAt'];
    DateTime created;
    if (ts is Timestamp) {
      created = ts.toDate();
    } else {
      created = DateTime.now();
    }
    final classes = d['enrolledClassIds'];
    final attachments = d['attachmentUrls'];
    return AppUser(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      email: (d['email'] as String?) ?? '',
      role: userRoleFromString(d['role'] as String?),
      createdAt: created,
      fcmToken: d['fcmToken'] as String?,
      enrolledClassIds: classes is List ? classes.cast<String>() : const [],
      photoUrl: d['photoUrl'] as String?,
      bio: d['bio'] as String?,
      attachmentUrls: attachments is List ? attachments.cast<String>() : const [],
    );
  }

  Map<String, dynamic> toWrite() {
    return {
      'name': name,
      'email': email,
      'role': userRoleToString(role),
      'createdAt': FieldValue.serverTimestamp(),
      'enrolledClassIds': enrolledClassIds,
      if (photoUrl != null && photoUrl!.isNotEmpty) 'photoUrl': photoUrl,
      if (bio != null && bio!.isNotEmpty) 'bio': bio,
      if (attachmentUrls.isNotEmpty) 'attachmentUrls': attachmentUrls,
    };
  }
}
