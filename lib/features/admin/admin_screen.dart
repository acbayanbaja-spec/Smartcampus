import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_branding.dart';
import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_primary_button.dart';

class AdminConsoleScreen extends ConsumerStatefulWidget {
  const AdminConsoleScreen({super.key});

  @override
  ConsumerState<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends ConsumerState<AdminConsoleScreen> {
  var _busy = false;

  Future<void> _seed() async {
    setState(() => _busy = true);
    try {
      final fs = ref.read(firestoreProvider);
      final batch = fs.batch();

      void setDoc(DocumentReference<Map<String, dynamic>> docRef, Map<String, dynamic> data) {
        batch.set(docRef, data, SetOptions(merge: true));
      }

      setDoc(fs.collection('subjects').doc('cs101'), {
        'name': 'Computer Science 101',
        'code': 'CS101',
      });
      setDoc(fs.collection('subjects').doc('math100'), {
        'name': 'College Algebra',
        'code': 'MATH100',
      });

      setDoc(fs.collection('class_stats').doc('class_cs101'), {
        'totalSessions': 8,
      });

      final questions = <Map<String, dynamic>>[
        {
          'id': 'q_e1',
          'questionText': 'What does CPU stand for?',
          'options': ['Central Processing Unit', 'Computer Personal Unit', 'Central Print Utility'],
          'correctAnswer': 'Central Processing Unit',
          'difficulty': 'easy',
        },
        {
          'id': 'q_e2',
          'questionText': 'Which data structure is FIFO?',
          'options': ['Queue', 'Stack', 'Binary tree'],
          'correctAnswer': 'Queue',
          'difficulty': 'easy',
        },
        {
          'id': 'q_m1',
          'questionText': 'HTTP 404 means:',
          'options': ['Not Found', 'OK', 'Unauthorized'],
          'correctAnswer': 'Not Found',
          'difficulty': 'medium',
        },
        {
          'id': 'q_m2',
          'questionText': 'Big-O of binary search (sorted array):',
          'options': ['O(log n)', 'O(n)', 'O(1)'],
          'correctAnswer': 'O(log n)',
          'difficulty': 'medium',
        },
        {
          'id': 'q_h1',
          'questionText': 'CAP theorem excludes which combination at once?',
          'options': [
            'Consistency + Availability + Partition tolerance simultaneously without trade-offs',
            'Latency + Throughput',
            'Read + Write',
          ],
          'correctAnswer':
              'Consistency + Availability + Partition tolerance simultaneously without trade-offs',
          'difficulty': 'hard',
        },
        {
          'id': 'q_h2',
          'questionText': 'A pure functional reducer should be:',
          'options': ['Side-effect free', 'Random', 'Stateful'],
          'correctAnswer': 'Side-effect free',
          'difficulty': 'hard',
        },
      ];

      for (final q in questions) {
        final id = q['id'] as String;
        final refDoc = fs.collection('questions').doc('cs101').collection('questions').doc(id);
        setDoc(refDoc, {
          'questionText': q['questionText'],
          'options': q['options'],
          'correctAnswer': q['correctAnswer'],
          'difficulty': q['difficulty'],
        });
      }

      setDoc(fs.collection('announcements').doc('welcome'), {
        'title': 'Welcome to $kAppDisplayName',
        'body': 'Attendance QR, adaptive quizzes, and risk alerts are live. Teachers can open sessions from the home dashboard.',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      final auth = ref.read(firebaseAuthProvider).currentUser;
      if (auth != null) {
        final uid = auth.uid;
        final sched = fs.collection('users').doc(uid).collection('schedule');
        final grades = fs.collection('users').doc(uid).collection('grades');

        final b2 = fs.batch();
        b2.set(sched.doc('mon_cs'), {
          'subjectId': 'cs101',
          'title': 'CS101 Lecture',
          'weekday': 1,
          'start': '09:00',
          'end': '10:30',
          'room': 'Lab 3',
        });
        b2.set(sched.doc('wed_math'), {
          'subjectId': 'math100',
          'title': 'Algebra',
          'weekday': 3,
          'start': '13:00',
          'end': '14:30',
          'room': 'Hall B',
        });
        b2.set(grades.doc('g_cs_mid'), {
          'subjectId': 'cs101',
          'subjectName': 'Computer Science 101',
          'score': 88,
          'maxScore': 100,
          'term': 'Midterm',
        });
        await b2.commit();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seed complete: subjects, questions, announcement, sample schedule/grades for you.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Admin console')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Bootstrap Firestore with realistic demo documents (subjects, question bank, announcements, and your personal schedule/grades).',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.35),
          ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: 'Seed demo curriculum',
            icon: Icons.cloud_upload_outlined,
            loading: _busy,
            onPressed: _busy ? null : _seed,
          ),
        ],
      ),
    );
  }
}
