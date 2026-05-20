import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  StorageService(this._storage);

  final FirebaseStorage _storage;

  Reference _userRoot(String uid) => _storage.ref('user_profiles/$uid');

  Future<String> uploadAvatar(String uid, Uint8List bytes, String contentType) async {
    final ref = _userRoot(uid).child('avatar.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  Future<String> uploadAttachment(String uid, Uint8List bytes, String filename, String contentType) async {
    final safe = filename.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final ref = _userRoot(uid).child('files/${DateTime.now().millisecondsSinceEpoch}_$safe');
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    final url = await ref.getDownloadURL();
    debugPrint('StorageService.uploadAttachment ok: $url');
    return url;
  }
}
