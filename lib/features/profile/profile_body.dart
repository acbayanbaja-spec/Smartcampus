import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/app_text_field.dart';

class ProfileBody extends ConsumerWidget {
  const ProfileBody({super.key, this.compact = false, this.onEditTap});

  final bool compact;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserProvider).valueOrNull;
    if (user == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          compact ? 'Sign in to view your profile.' : 'No profile loaded.',
          textAlign: TextAlign.center,
        ),
      );
    }

    void openEdit() {
      if (onEditTap != null) {
        onEditTap!();
      } else {
        context.push('/profile/edit');
      }
    }

    return ListView(
      shrinkWrap: compact,
      physics: compact ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.all(compact ? 0 : 16),
      children: [
        AppCard(
          onTap: openEdit,
          child: Row(
            children: [
              Hero(
                tag: 'profile-avatar-${user.id}',
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: DesignTokens.sky,
                  backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null || user.photoUrl!.isEmpty
                      ? Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: DesignTokens.skyDeep,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    if (user.bio != null && user.bio!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        user.bio!,
                        maxLines: compact ? 2 : 4,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: DesignTokens.ink.withValues(alpha: 0.65),
                              height: 1.35,
                            ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Tap to edit profile',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: DesignTokens.skyDeep,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: DesignTokens.ink.withValues(alpha: 0.35)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('Email'),
          subtitle: Text(user.email),
        ),
        ListTile(
          leading: const Icon(Icons.school_outlined),
          title: const Text('Role'),
          subtitle: Text(user.role.name),
        ),
        ListTile(
          leading: const Icon(Icons.class_outlined),
          title: const Text('Enrolled classes'),
          subtitle: Text(
            user.enrolledClassIds.isEmpty ? 'None' : user.enrolledClassIds.join(', '),
          ),
        ),
        if (user.attachmentUrls.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Portfolio',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...user.attachmentUrls.map(
            (url) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                child: ListTile(
                  dense: true,
                  title: Text(
                    Uri.tryParse(url)?.pathSegments.isNotEmpty == true
                        ? Uri.parse(url).pathSegments.last
                        : 'File',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                  onTap: () async {
                    final uri = Uri.tryParse(url);
                    if (uri != null) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
        const Divider(height: 32),
        const _EnrollPanel(),
        const SizedBox(height: 16),
        AppPrimaryButton(
          label: 'Sign out',
          icon: Icons.logout,
          onPressed: () async {
            await ref.read(authServiceProvider).signOut();
            if (context.mounted) context.go('/auth/welcome');
          },
        ),
      ],
    );
  }
}

class _EnrollPanel extends ConsumerStatefulWidget {
  const _EnrollPanel();

  @override
  ConsumerState<_EnrollPanel> createState() => _EnrollPanelState();
}

class _EnrollPanelState extends ConsumerState<_EnrollPanel> {
  final _classId = TextEditingController(text: 'class_cs101');

  @override
  void dispose() {
    _classId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Join a class',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        AppTextField(controller: _classId, label: 'Class ID'),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () async {
            final auth = ref.read(firebaseAuthProvider).currentUser;
            if (auth == null) return;
            await ref.read(userServiceProvider).enrollClass(auth.uid, _classId.text.trim());
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enrolled')));
            }
          },
          child: const Text('Save enrollment'),
        ),
      ],
    );
  }
}
