import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_branding.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/design_tokens.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool(AppPrefsKeys.onboardingComplete) ?? false;
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      context.go('/home');
      return;
    }
    if (!done) {
      context.go('/onboarding');
      return;
    }
    context.go('/auth/welcome');
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE8F1FF),
              Color(0xFFF1EBFF),
              Color(0xFFFFF0E8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                boxShadow: DesignTokens.softShadow(context),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: DesignTokens.heroOrb(DesignTokens.sky, DesignTokens.skyDeep),
                    child: const Icon(Icons.school_rounded, size: 56, color: DesignTokens.skyDeep),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    kAppDisplayName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: DesignTokens.ink,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adaptive learning · Live attendance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DesignTokens.ink.withValues(alpha: 0.55),
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: DesignTokens.skyDeep.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
