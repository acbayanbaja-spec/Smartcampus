import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/design_tokens.dart';
import '../../models/question_model.dart';
import '../../providers/app_providers.dart';
import '../../services/quiz_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_primary_button.dart';

class QuizHubScreen extends ConsumerWidget {
  const QuizHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.read(academicServiceProvider).subjectsStream();
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Adaptive quizzes')),
      body: StreamBuilder(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No subjects yet — ask an admin to seed data.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final s = list[i];
              return AppCard(
                onTap: () => context.push('/quiz/${s.id}/play'),
                child: Row(
                  children: [
                    const Icon(Icons.menu_book_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            s.code,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({super.key, required this.subjectId});

  final String subjectId;

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  final _page = PageController();
  var _loading = true;
  String? _error;
  List<QuestionModel> _questions = const [];
  QuestionDifficulty _difficulty = QuestionDifficulty.easy;
  int _index = 0;
  final List<int> _choices = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      await _load();
    });
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    final quiz = ref.read(quizServiceProvider);
    try {
      final last = await quiz.latestAttempt(auth.uid, widget.subjectId);
      final start = last == null
          ? QuestionDifficulty.easy
          : nextDifficulty(scorePercent: last.score, current: last.difficulty);
      final qs = await quiz.pickQuestions(
        subjectId: widget.subjectId,
        difficulty: start,
        excludeIds: const {},
        count: 5,
      );
      setState(() {
        _difficulty = start;
        _questions = qs;
        _choices.clear();
        for (var i = 0; i < qs.length; i++) {
          _choices.add(-1);
        }
        _loading = false;
        _error = qs.isEmpty ? 'No questions for this subject yet.' : null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  double _scorePercent() {
    if (_questions.isEmpty) return 0;
    var correct = 0;
    for (var i = 0; i < _questions.length; i++) {
      final picked = _choices[i];
      if (picked < 0) continue;
      if (_questions[i].options[picked] == _questions[i].correctAnswer) {
        correct++;
      }
    }
    return (correct / _questions.length) * 100.0;
  }

  Future<void> _submit() async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    for (var i = 0; i < _questions.length; i++) {
      if (_choices[i] < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Answer every question before submitting.')),
        );
        return;
      }
    }
    final quiz = ref.read(quizServiceProvider);
    final answers = <Map<String, dynamic>>[];
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      answers.add({
        'questionId': q.id,
        'picked': q.options[_choices[i]],
        'correct': q.correctAnswer,
      });
    }
    final score = _scorePercent();
    final id = await quiz.saveAttempt(
      userId: auth.uid,
      subjectId: widget.subjectId,
      scorePercent: score,
      difficulty: _difficulty,
      answers: answers,
    );

    final risk = ref.read(riskServiceProvider);
    final appUser = await ref.read(userServiceProvider).getUser(auth.uid);
    await risk.recalculateForStudent(
      userId: auth.uid,
      enrolledClassIds: appUser?.enrolledClassIds ?? const [],
    );

    if (!mounted) return;
    context.go(
      '/quiz/${widget.subjectId}/result/$id?score=${score.toStringAsFixed(0)}&from=${difficultyToString(_difficulty)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_error!))),
      );
    }

    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(
        title: Text('Quiz • ${_difficulty.name.toUpperCase()}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text('${_index + 1}/${_questions.length}'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(value: (_index + 1) / _questions.length),
          Expanded(
            child: PageView.builder(
              controller: _page,
              itemCount: _questions.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final q = _questions[i];
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView(
                    children: [
                      Text(
                        q.questionText,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 16),
                      ...List.generate(q.options.length, (oi) {
                        final selected = _choices[i] == oi;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            onTap: () => setState(() => _choices[i] = oi),
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(q.options[oi])),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _index == 0
                        ? null
                        : () async {
                            await _page.previousPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            );
                          },
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _index == _questions.length - 1
                        ? _submit
                        : () async {
                            await _page.nextPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            );
                          },
                    child: Text(_index == _questions.length - 1 ? 'Submit' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.subjectId,
    required this.attemptId,
    required this.score,
    required this.fromDifficulty,
  });

  final String subjectId;
  final String attemptId;
  final double score;
  final QuestionDifficulty fromDifficulty;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final next = nextDifficulty(scorePercent: score, current: fromDifficulty);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Quiz results')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppCard(
              child: Column(
                children: [
                  Text(
                    '${score.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Next recommended difficulty: ${next.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your attempt is stored in Firestore under quizzes/{userId}/attempts/$attemptId',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(),
            AppPrimaryButton(
              label: 'Back to quizzes',
              onPressed: () => context.go('/quiz'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }
}
