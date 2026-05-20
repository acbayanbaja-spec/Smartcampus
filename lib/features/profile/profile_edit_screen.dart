import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/utils/firebase_errors.dart';
import '../../models/app_user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/app_text_field.dart';

const _maxAttachments = 5;
const _maxBytes = 4 * 1024 * 1024;

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  var _busy = false;
  var _syncedFromUser = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _bio = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save(AppUser current) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty.')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(userServiceProvider).updateUserFields(auth.uid, {
        'name': name,
        'bio': _bio.text.trim(),
      });
      if (name != auth.displayName) {
        await auth.updateDisplayName(name);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(formatFirebaseError(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAvatar(AppUser current) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 88,
    );
    if (img == null) return;
    final bytes = await img.readAsBytes();
    if (bytes.length > _maxBytes) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image is too large (max 4 MB).')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final url = await ref.read(storageServiceProvider).uploadAvatar(
            auth.uid,
            bytes,
            'image/jpeg',
          );
      await ref.read(userServiceProvider).updateUserFields(auth.uid, {'photoUrl': url});
      await auth.updatePhotoURL(url);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(formatFirebaseError(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addFile(AppUser current) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    if (current.attachmentUrls.length >= _maxAttachments) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You can attach up to $_maxAttachments files.')),
      );
      return;
    }
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx', 'txt'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final f = res.files.first;
    final bytes = f.bytes;
    if (bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read file data on this device.')),
      );
      return;
    }
    if (bytes.length > _maxBytes) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File is too large (max 4 MB).')),
      );
      return;
    }
    final ext = (f.extension ?? 'bin').toLowerCase();
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'jpg' || 'jpeg' => 'image/jpeg',
      'doc' => 'application/msword',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'txt' => 'text/plain',
      _ => 'application/octet-stream',
    };
    setState(() => _busy = true);
    try {
      final url = await ref.read(storageServiceProvider).uploadAttachment(
            auth.uid,
            Uint8List.fromList(bytes),
            f.name,
            mime,
          );
      final next = [...current.attachmentUrls, url];
      await ref.read(userServiceProvider).updateUserFields(auth.uid, {'attachmentUrls': next});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File attached')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(formatFirebaseError(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeAttachment(AppUser current, String url) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    final next = current.attachmentUrls.where((e) => e != url).toList();
    setState(() => _busy = true);
    try {
      await ref.read(userServiceProvider).updateUserFields(auth.uid, {'attachmentUrls': next});
      try {
        await FirebaseStorage.instance.refFromURL(url).delete();
      } catch (_) {
        // Object may already be gone; Firestore is source of truth for the list.
      }
      if (!mounted) return;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(formatFirebaseError(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(appUserProvider);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(
        title: const Text('Edit profile'),
        backgroundColor: DesignTokens.canvas,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (AppUser? user) {
          if (user == null) {
            return const Center(child: Text('Profile not available.'));
          }
          if (!_syncedFromUser) {
            _syncedFromUser = true;
            _name.text = user.name;
            _bio.text = user.bio ?? '';
          }
          return AbsorbPointer(
            absorbing: _busy,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) {
                      return Transform.scale(
                        scale: 0.92 + 0.08 * t,
                        child: Opacity(opacity: t, child: child),
                      );
                    },
                    child: GestureDetector(
                      onTap: () => _pickAvatar(user),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Hero(
                            tag: 'profile-avatar-${user.id}',
                            child: CircleAvatar(
                              radius: 56,
                              backgroundColor: DesignTokens.sky,
                              backgroundImage:
                                  user.photoUrl != null && user.photoUrl!.isNotEmpty
                                      ? NetworkImage(user.photoUrl!)
                                      : null,
                              child: user.photoUrl == null || user.photoUrl!.isEmpty
                                  ? Text(
                                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w900,
                                        color: DesignTokens.skyDeep,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(blurRadius: 8, color: Color(0x22000000)),
                              ],
                            ),
                            child: const Icon(Icons.camera_alt_rounded, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Tap photo to change',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: DesignTokens.ink.withValues(alpha: 0.55),
                        ),
                  ),
                ),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(controller: _name, label: 'Display name'),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _bio,
                        label: 'Bio (optional)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Portfolio files',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Up to $_maxAttachments documents or images (max 4 MB each).',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: DesignTokens.ink.withValues(alpha: 0.55),
                        height: 1.35,
                      ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _addFile(user),
                  icon: const Icon(Icons.attach_file_rounded),
                  label: const Text('Add file'),
                ),
                const SizedBox(height: 12),
                ...user.attachmentUrls.map(
                  (url) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        title: Text(
                          Uri.tryParse(url)?.pathSegments.isNotEmpty == true
                              ? Uri.parse(url).pathSegments.last
                              : 'Attachment',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _removeAttachment(user, url),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AppPrimaryButton(
                  label: 'Save changes',
                  loading: _busy,
                  useGradient: false,
                  onPressed: () => _save(user),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
