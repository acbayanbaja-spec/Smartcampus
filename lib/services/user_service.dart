import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class UserService {
  UserService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> userRef(String uid) =>
      _firestore.collection('users').doc(uid);

  /// Emits profile updates; on Firestore stream errors (e.g. rules) emits `null` so UI can recover.
  Stream<AppUser?> watchUser(String uid) {
    return Stream<AppUser?>.multi((controller) {
      final sub = userRef(uid).snapshots().listen(
            (s) {
              try {
                if (!s.exists || s.data() == null) {
                  controller.add(null);
                } else {
                  controller.add(AppUser.fromDoc(s));
                }
              } catch (e, st) {
                debugPrint('UserService.watchUser parse: $e\n$st');
                controller.add(null);
              }
            },
            onError: (Object e, StackTrace st) {
              debugPrint('UserService.watchUser: $e\n$st');
              controller.add(null);
            },
            onDone: controller.close,
          );
      controller.onCancel = () => sub.cancel();
    });
  }

  Future<AppUser?> getUser(String uid) async {
    try {
      final s = await userRef(uid).get();
      if (!s.exists || s.data() == null) return null;
      return AppUser.fromDoc(s);
    } on FirebaseException catch (e, st) {
      debugPrint('UserService.getUser: $e\n$st');
      return null;
    }
  }

  Future<void> enrollClass(String uid, String classId) async {
    await userRef(uid).update({
      'enrolledClassIds': FieldValue.arrayUnion([classId]),
    });
  }

  /// Partial profile update (name, bio, photoUrl, attachmentUrls, etc.).
  Future<void> updateUserFields(String uid, Map<String, dynamic> patch) async {
    if (patch.isEmpty) return;
    await userRef(uid).update(patch);
  }
}
