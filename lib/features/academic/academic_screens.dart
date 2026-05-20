import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.read(academicServiceProvider).subjectsStream();
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Subjects')),
      body: StreamBuilder(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final s = list[i];
              return AppCard(
                child: ListTile(
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(s.code),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    if (auth == null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: Text('Not signed in')),
      );
    }
    final stream = ref.read(academicServiceProvider).scheduleStream(auth.uid);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Class schedule')),
      body: StreamBuilder(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No schedule yet — seed from Admin console.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final e = list[i];
              return AppCard(
                child: ListTile(
                  title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('Day ${e.weekday} • ${e.start}–${e.end} • ${e.room}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class GradesScreen extends ConsumerWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    if (auth == null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: Text('Not signed in')),
      );
    }
    final stream = ref.read(academicServiceProvider).gradesStream(auth.uid);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Grades')),
      body: StreamBuilder(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No grades posted yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final g = list[i];
              final pct = g.maxScore == 0 ? 0 : (g.score / g.maxScore) * 100;
              return AppCard(
                child: ListTile(
                  title: Text(g.subjectName, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${g.term} • ${pct.toStringAsFixed(0)}%'),
                  trailing: Text(
                    '${g.score.toStringAsFixed(0)}/${g.maxScore.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AttendanceHistoryScreen extends ConsumerWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    final appUser = ref.watch(appUserProvider).valueOrNull;
    if (auth == null || appUser == null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: Text('Not signed in')),
      );
    }
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Attendance history')),
      body: FutureBuilder(
        future: ref.read(academicServiceProvider).attendanceHistory(
              auth.uid,
              appUser.enrolledClassIds,
            ),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final logs = snap.data!;
          if (logs.isEmpty) {
            return const Center(child: Text('No attendance logs yet — scan a class QR.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final l = logs[i];
              return AppCard(
                child: ListTile(
                  title: Text('Class ${l.classId}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(l.timestamp.toLocal().toString()),
                  trailing: Chip(label: Text(l.status)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
