import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/design_tokens.dart';
import '../../models/app_user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';
import '../profile/profile_body.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  int _chip = 0;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(appUserProvider);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      extendBody: true,
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _FirestoreIssue(message: '$e'),
        data: (AppUser? user) {
          if (user == null) {
            return _FirestoreIssue(
              message:
                  'Signed in, but your campus profile could not be loaded. '
                  'This usually means Firestore rules are blocking reads on users/{yourUid}.',
            );
          }
          return IndexedStack(
            index: _tab,
            children: [
              _HomeDiscover(
                user: user,
                chip: _chip,
                onChip: (i) => setState(() => _chip = i),
                onOpenNotifications: () => context.push('/notifications'),
              ),
              _LearnTab(onOpenQuiz: () => context.push('/quiz')),
              _CampusTab(user: user),
              _AlertsTab(),
              ProfileBody(
                compact: true,
                onEditTap: () => context.push('/profile/edit'),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: userAsync.maybeWhen(
        data: (u) => u == null
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                    boxShadow: DesignTokens.softShadow(context),
                  ),
                  child: NavigationBar(
                    height: 72,
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book_rounded),
                        label: 'Learn',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.apartment_outlined),
                        selectedIcon: Icon(Icons.apartment_rounded),
                        label: 'Campus',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.notifications_outlined),
                        selectedIcon: Icon(Icons.notifications_rounded),
                        label: 'Alerts',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Me',
                      ),
                    ],
                  ),
                ),
              ),
        orElse: () => null,
      ),
    );
  }
}

class _FirestoreIssue extends StatelessWidget {
  const _FirestoreIssue({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.lock_outline_rounded, size: 52, color: DesignTokens.peachDeep),
                const SizedBox(height: 16),
                Text(
                  'Firestore access',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        color: DesignTokens.ink.withValues(alpha: 0.7),
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Replace any rule that says allow read, write: if false. '
                  'Use the firestore.rules file in this project (signed-in users), then deploy:',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  'firebase deploy --only firestore:rules',
                  style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeDiscover extends StatelessWidget {
  const _HomeDiscover({
    required this.user,
    required this.chip,
    required this.onChip,
    required this.onOpenNotifications,
  });

  final AppUser user;
  final int chip;
  final ValueChanged<int> onChip;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final tiles = _tilesForRole(context, user).where((t) {
      if (chip == 0) return true;
      if (chip == 1) return t.cat == 1;
      return t.cat == 2;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${user.name.split(' ').first} 👋',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: DesignTokens.ink,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Let’s keep momentum on your goals today.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: DesignTokens.ink.withValues(alpha: 0.55),
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onOpenNotifications,
                  icon: const Icon(Icons.notifications_outlined),
                ),
                const SizedBox(width: 4),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: DesignTokens.sky,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: DesignTokens.skyDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: TextField(
              readOnly: true,
              onTap: () => context.push('/quiz'),
              decoration: InputDecoration(
                hintText: 'Search modules, subjects, quizzes…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => context.push('/academic/subjects'),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(label: 'All', selected: chip == 0, onTap: () => onChip(0)),
                  _FilterChip(label: 'Study', selected: chip == 1, onTap: () => onChip(1)),
                  _FilterChip(label: 'Campus', selected: chip == 2, onTap: () => onChip(2)),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Featured',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: DesignTokens.ink,
                  ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 168,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: _featuredCards(context, user),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Your modules',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: DesignTokens.ink,
                  ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          sliver: SliverList.separated(
            itemBuilder: (_, i) => _ModuleRow(tile: tiles[i]),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemCount: tiles.length,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: selected ? DesignTokens.skyDeep : Colors.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        elevation: selected ? 0 : 0,
        shadowColor: Colors.black12,
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : DesignTokens.ink.withValues(alpha: 0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.tile});

  final _HomeTile tile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: tile.onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tile.accent, tile.accent.withValues(alpha: 0.65)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(tile.icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tile.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: DesignTokens.ink,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  tile.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: DesignTokens.ink.withValues(alpha: 0.55),
                      ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: DesignTokens.ink.withValues(alpha: 0.35)),
        ],
      ),
    );
  }
}

List<Widget> _featuredCards(BuildContext context, AppUser user) {
  final role = user.role;
  final cards = <Widget>[
    _HeroCourseCard(
      title: 'Adaptive quizzes',
      subtitle: 'Difficulty that adapts to you',
      colors: const [DesignTokens.skyDeep, Color(0xFF6BA3FF)],
      icon: Icons.quiz_rounded,
      onTap: () => context.push('/quiz'),
    ),
    _HeroCourseCard(
      title: 'Academic radar',
      subtitle: 'Risk insights in one tap',
      colors: const [DesignTokens.lilacDeep, Color(0xFFB99CFF)],
      icon: Icons.health_and_safety_rounded,
      onTap: () => context.push('/risk'),
    ),
  ];
  if (role == UserRole.student) {
    cards.insert(
      0,
      _HeroCourseCard(
        title: 'Scan attendance',
        subtitle: 'One-tap check-in',
        colors: const [DesignTokens.mintDeep, Color(0xFF5ED4B2)],
        icon: Icons.qr_code_scanner_rounded,
        onTap: () => context.push('/attendance/scan'),
      ),
    );
  } else if (role == UserRole.teacher) {
    cards.insert(
      0,
      _HeroCourseCard(
        title: 'Open class QR',
        subtitle: 'Start a live session',
        colors: const [DesignTokens.peachDeep, Color(0xFFFFB088)],
        icon: Icons.qr_code_2_rounded,
        onTap: () => context.push('/attendance/generate'),
      ),
    );
  } else {
    cards.insert(
      0,
      _HeroCourseCard(
        title: 'Admin console',
        subtitle: 'Seed curriculum data',
        colors: const [DesignTokens.peachDeep, Color(0xFFFFB088)],
        icon: Icons.admin_panel_settings_rounded,
        onTap: () => context.push('/admin'),
      ),
    );
  }
  return cards;
}

class _HeroCourseCard extends StatelessWidget {
  const _HeroCourseCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: onTap,
        child: Ink(
          width: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Colors.white, size: 32),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnTab extends StatelessWidget {
  const _LearnTab({required this.onOpenQuiz});

  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text(
          'Learning hub',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Jump into adaptive quizzes or browse your subject catalog.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DesignTokens.ink.withValues(alpha: 0.55),
                height: 1.4,
              ),
        ),
        const SizedBox(height: 22),
        AppCard(
          onTap: onOpenQuiz,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: DesignTokens.sky,
              child: Icon(Icons.quiz_outlined, color: DesignTokens.skyDeep),
            ),
            title: const Text('Adaptive quizzes', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Personalized difficulty & review'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => context.push('/academic/subjects'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: DesignTokens.lilac,
              child: Icon(Icons.auto_stories_outlined, color: DesignTokens.lilacDeep),
            ),
            title: const Text('Subjects', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Your course catalog'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => context.push('/academic/grades'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: DesignTokens.peach,
              child: Icon(Icons.grade_outlined, color: DesignTokens.peachDeep),
            ),
            title: const Text('Grades', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Official marks & terms'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      ],
    );
  }
}

class _CampusTab extends StatelessWidget {
  const _CampusTab({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text(
          'Campus',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Attendance, schedule, and tuition in one place.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DesignTokens.ink.withValues(alpha: 0.55),
                height: 1.4,
              ),
        ),
        const SizedBox(height: 22),
        if (user.role == UserRole.student)
          AppCard(
            onTap: () => context.push('/attendance/scan'),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.qr_code_scanner_rounded, size: 32, color: DesignTokens.skyDeep),
              title: const Text('Scan attendance QR', style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('Mark present in seconds'),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
        if (user.role == UserRole.teacher) ...[
          AppCard(
            onTap: () => context.push('/attendance/generate'),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.qr_code_2_rounded, size: 32, color: DesignTokens.peachDeep),
              title: const Text('Generate class QR', style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('Timed session for your class'),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 12),
        ],
        AppCard(
          onTap: () => context.push('/academic/schedule'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_month_outlined, color: DesignTokens.lilacDeep),
            title: const Text('Schedule', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Weekly timetable'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => context.push('/academic/attendance'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.fact_check_outlined, color: DesignTokens.mintDeep),
            title: const Text('Attendance history', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Your check-ins'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => context.push('/payments'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.payments_outlined, color: DesignTokens.ink),
            title: const Text('Tuition & payments', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('Balances and receipts'),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      ],
    );
  }
}

class _AlertsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    if (auth == null) {
      return const Center(child: Text('Not signed in'));
    }
    final stream = ref.watch(inboxServiceProvider).userNotifications(auth.uid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            'Alerts',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: OutlinedButton.icon(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: const Text('Open full inbox'),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder(
            stream: stream,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return Center(
                  child: Text(
                    'No alerts yet.',
                    style: TextStyle(color: DesignTokens.ink.withValues(alpha: 0.55)),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final n = list[i];
                  return AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w900)),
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
        ),
      ],
    );
  }
}

class _HomeTile {
  _HomeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.cat,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  /// 1 = study / academics, 2 = campus / logistics
  final int cat;
  final Color accent;
}

List<_HomeTile> _tilesForRole(BuildContext context, AppUser user) {
  final role = user.role;
  final tiles = <_HomeTile>[
    _HomeTile(
      icon: Icons.auto_stories_outlined,
      title: 'Subjects',
      subtitle: 'Browse your catalog',
      onTap: () => context.push('/academic/subjects'),
      cat: 1,
      accent: DesignTokens.lilacDeep,
    ),
    _HomeTile(
      icon: Icons.calendar_month_outlined,
      title: 'Schedule',
      subtitle: 'Weekly timetable',
      onTap: () => context.push('/academic/schedule'),
      cat: 2,
      accent: DesignTokens.skyDeep,
    ),
    _HomeTile(
      icon: Icons.grade_outlined,
      title: 'Grades',
      subtitle: 'Official marks',
      onTap: () => context.push('/academic/grades'),
      cat: 1,
      accent: DesignTokens.peachDeep,
    ),
    _HomeTile(
      icon: Icons.fact_check_outlined,
      title: 'Attendance history',
      subtitle: 'Your check-ins',
      onTap: () => context.push('/academic/attendance'),
      cat: 2,
      accent: DesignTokens.mintDeep,
    ),
    _HomeTile(
      icon: Icons.quiz_outlined,
      title: 'Adaptive quizzes',
      subtitle: 'Difficulty adjusts to you',
      onTap: () => context.push('/quiz'),
      cat: 1,
      accent: DesignTokens.skyDeep,
    ),
    _HomeTile(
      icon: Icons.health_and_safety_outlined,
      title: 'Academic risk',
      subtitle: 'Live monitoring',
      onTap: () => context.push('/risk'),
      cat: 1,
      accent: DesignTokens.lilacDeep,
    ),
    _HomeTile(
      icon: Icons.payments_outlined,
      title: 'Tuition & payments',
      subtitle: 'Balances and receipts',
      onTap: () => context.push('/payments'),
      cat: 2,
      accent: DesignTokens.peachDeep,
    ),
  ];

  if (role == UserRole.student) {
    tiles.insert(
      0,
      _HomeTile(
        icon: Icons.qr_code_scanner_rounded,
        title: 'Scan attendance QR',
        subtitle: 'Mark present in seconds',
        onTap: () => context.push('/attendance/scan'),
        cat: 2,
        accent: DesignTokens.mintDeep,
      ),
    );
  }

  if (role == UserRole.teacher) {
    tiles.insert(
      0,
      _HomeTile(
        icon: Icons.qr_code_2_rounded,
        title: 'Generate class QR',
        subtitle: 'Open a timed session',
        onTap: () => context.push('/attendance/generate'),
        cat: 2,
        accent: DesignTokens.peachDeep,
      ),
    );
  }

  if (role == UserRole.admin) {
    tiles.insert(
      0,
      _HomeTile(
        icon: Icons.admin_panel_settings_outlined,
        title: 'Admin console',
        subtitle: 'Seed curriculum & announcements',
        onTap: () => context.push('/admin'),
        cat: 2,
        accent: DesignTokens.lilacDeep,
      ),
    );
  }

  return tiles;
}
