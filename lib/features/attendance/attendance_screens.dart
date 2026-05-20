import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/attendance_models.dart';
import '../../core/theme/design_tokens.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/app_text_field.dart';

class QrGenerateScreen extends ConsumerStatefulWidget {
  const QrGenerateScreen({super.key});

  @override
  ConsumerState<QrGenerateScreen> createState() => _QrGenerateScreenState();
}

class _QrGenerateScreenState extends ConsumerState<QrGenerateScreen> {
  final _classId = TextEditingController(text: 'class_cs101');
  final _subjectId = TextEditingController(text: 'cs101');
  String? _payload;
  QrClassSession? _session;

  @override
  void dispose() {
    _classId.dispose();
    _subjectId.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    final svc = ref.read(qrSessionServiceProvider);
    final session = await svc.createSession(
      classId: _classId.text.trim(),
      subjectId: _subjectId.text.trim(),
      teacherId: auth.uid,
    );
    final payload = svc.encodeQrPayload(session.id, session.token);
    setState(() {
      _session = session;
      _payload = payload;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.canvas,
      appBar: AppBar(title: const Text('Generate attendance QR')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(controller: _classId, label: 'Class ID'),
          const SizedBox(height: 12),
          AppTextField(controller: _subjectId, label: 'Subject ID'),
          const SizedBox(height: 16),
          AppPrimaryButton(label: 'Create timed session', onPressed: _generate),
          const SizedBox(height: 16),
          if (_payload != null) ...[
            AppCard(
              child: Column(
                children: [
                  Text(
                    'Session active until',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _session == null ? '' : _session!.endsAt.toLocal().toString(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: QrImageView(
                      data: _payload!,
                      version: QrVersions.auto,
                      size: 220,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _payload!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  final _scanner = MobileScannerController();
  var _busy = false;
  var _requireGps = false;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _handleCode(String raw) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final auth = ref.read(firebaseAuthProvider).currentUser;
      if (auth == null) return;

      if (_requireGps) {
        final ok = await ref.read(campusGeoServiceProvider).isWithinCampus();
        if (!ok) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Outside campus radius — attendance blocked.')),
          );
          return;
        }
      }

      final qr = ref.read(qrSessionServiceProvider);
      final parsed = qr.decodeQrPayload(raw);
      if (parsed == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid QR payload')),
        );
        return;
      }

      final session = await qr.getSession(parsed['sessionId']!);
      if (session == null || session.token != parsed['token']) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session not found or token mismatch')),
        );
        return;
      }

      final now = DateTime.now();
      if (!session.isActiveAt(now)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session is not active (time window)')),
        );
        return;
      }

      final attendance = ref.read(attendanceServiceProvider);
      final dup = await attendance.hasCheckedIn(
        classId: session.classId,
        sessionId: session.id,
        studentId: auth.uid,
      );
      if (dup) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Already marked for this session')),
        );
        return;
      }

      await attendance.markPresent(
        classId: session.classId,
        sessionId: session.id,
        studentId: auth.uid,
      );

      final risk = ref.read(riskServiceProvider);
      final appUser = await ref.read(userServiceProvider).getUser(auth.uid);
      await risk.recalculateForStudent(
        userId: auth.uid,
        enrolledClassIds: appUser?.enrolledClassIds ?? const [],
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved')),
      );
      context.pop();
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
      appBar: AppBar(title: const Text('Scan attendance')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Campus GPS check'),
            subtitle: const Text('Optional — validates approximate distance from campus center'),
            value: _requireGps,
            onChanged: (v) => setState(() => _requireGps = v),
          ),
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _scanner,
                  onDetect: (capture) {
                    final barcodes = capture.barcodes;
                    if (barcodes.isEmpty) return;
                    final raw = barcodes.first.rawValue;
                    if (raw == null || raw.isEmpty) return;
                    _handleCode(raw);
                  },
                ),
                if (_busy)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x66000000),
                      child: Center(child: CircularProgressIndicator()),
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
