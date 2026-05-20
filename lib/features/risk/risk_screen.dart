import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../models/risk_analysis.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_primary_button.dart';

class RiskDashboardScreen extends ConsumerWidget {
  const RiskDashboardScreen({super.key});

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

    final riskStream = ref.read(riskServiceProvider).watchRisk(auth.uid);
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Academic risk')),
      body: StreamBuilder(
        stream: riskStream,
        builder: (context, snap) {
          final risk = snap.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (risk == null)
                AppCard(
                  child: Text(
                    'No analysis yet. Take a quiz or mark attendance, then tap refresh.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              else
                _RiskCard(risk: risk),
              const SizedBox(height: 12),
              AppPrimaryButton(
                label: 'Refresh analysis',
                icon: Icons.refresh,
                onPressed: () async {
                  await ref.read(riskServiceProvider).recalculateForStudent(
                        userId: auth.uid,
                        enrolledClassIds: appUser.enrolledClassIds,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Risk profile updated')),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Rule: attendance below 75% or quiz average below 60% flags risk. '
                'Severe gaps push the level to high.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RiskCard extends StatelessWidget {
  const _RiskCard({required this.risk});

  final RiskAnalysis risk;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (risk.riskLevel) {
      RiskLevel.low => scheme.primary,
      RiskLevel.medium => scheme.tertiary,
      RiskLevel.high => scheme.error,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current band: ${riskToString(risk.riskLevel).toUpperCase()}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
          ),
          const SizedBox(height: 12),
          _metric(context, 'Attendance rate', '${risk.attendanceRate.toStringAsFixed(0)}%'),
          const SizedBox(height: 8),
          _metric(context, 'Quiz average', '${risk.scoreAverage.toStringAsFixed(0)}%'),
          const SizedBox(height: 12),
          Text(
            risk.notes ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
          ),
          const SizedBox(height: 8),
          Text(
            'Updated ${risk.updatedAt.toLocal()}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
