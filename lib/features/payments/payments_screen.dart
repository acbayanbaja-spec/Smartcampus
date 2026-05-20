import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  var _seeded = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(firebaseAuthProvider).currentUser;
    if (auth == null) {
      return Scaffold(
        backgroundColor: DesignTokens.canvas,
        body: const Center(child: Text('Not signed in')),
      );
    }

    if (!_seeded) {
      _seeded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(paymentServiceProvider).seedSampleStatement(auth.uid);
      });
    }

    final tuition = ref.read(paymentServiceProvider).tuitionStream(auth.uid);
    final records = ref.read(paymentServiceProvider).recordsStream(auth.uid);

    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Tuition & payments')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder(
            stream: tuition,
            builder: (context, snap) {
              final t = snap.data;
              return AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t == null ? 'Loading balance…' : 'Balance due',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      t == null ? '—' : '${t.currency} ${t.balanceDue.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text('Receipts', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          StreamBuilder(
            stream: records,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return const Text('No payment records yet.');
              }
              return Column(
                children: list
                    .map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          child: ListTile(
                            title: Text(r.description, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text('Created ${r.createdAt.toLocal()}'),
                            trailing: Chip(
                              label: Text(r.status.toUpperCase()),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
