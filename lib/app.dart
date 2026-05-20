import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_branding.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';

class SmartCampusApp extends ConsumerStatefulWidget {
  const SmartCampusApp({super.key});

  @override
  ConsumerState<SmartCampusApp> createState() => _SmartCampusAppState();
}

class _SmartCampusAppState extends ConsumerState<SmartCampusApp> {
  var _messagingBootstrapped = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messagingBootstrapped) return;
    _messagingBootstrapped = true;
    Future(() async {
      try {
        final ms = ref.read(messagingServiceProvider);
        await ms.requestPermission();
        await ms.init();
      } catch (_) {
        // Messaging stays optional until Firebase is fully configured on device.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: kAppDisplayName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.light(),
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
