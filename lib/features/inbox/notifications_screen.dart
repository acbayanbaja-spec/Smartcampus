import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    if (auth == null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: Text('Not signed in')),
      );
    }

    final items = ref.read(inboxServiceProvider).userNotifications(auth.uid);
    final ann = ref.read(inboxServiceProvider).announcements();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: DesignTokens.canvas,
        appBar: AppBar(
          title: const Text('Notifications'),
          backgroundColor: DesignTokens.canvas,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Inbox'),
              Tab(text: 'Announcements'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            StreamBuilder(
              stream: items,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('No personal alerts yet.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final n = list[i];
                    return AppCard(
                      onTap: () => ref.read(inboxServiceProvider).markRead(auth.uid, n.id),
                      child: ListTile(
                        title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(n.body),
                        trailing: Icon(
                          n.read ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            StreamBuilder(
              stream: ann,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('No announcements yet.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final a = list[i];
                    return AppCard(
                      child: ListTile(
                        title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${a.body}\n\nPosted ${a.createdAt.toLocal()}'),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
