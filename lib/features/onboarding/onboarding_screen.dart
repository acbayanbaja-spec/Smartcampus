import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/design_tokens.dart';

class _Slide {
  const _Slide({
    required this.title,
    required this.body,
    required this.icon,
    required this.orbBg,
    required this.orbFg,
    required this.gradient,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color orbBg;
  final Color orbFg;
  final List<Color> gradient;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  static const _slides = [
    _Slide(
      title: 'Smart QR attendance',
      body:
          'Teachers launch a timed session. Students scan once — we block duplicates and respect the time window.',
      icon: Icons.qr_code_scanner_rounded,
      orbBg: DesignTokens.sky,
      orbFg: DesignTokens.skyDeep,
      gradient: [Color(0xFFE8F1FF), Color(0xFFF5F7FC)],
    ),
    _Slide(
      title: 'Adaptive learning paths',
      body:
          'Quizzes respond to how you perform — level up when you excel, get support when you need a refresher.',
      icon: Icons.auto_graph_rounded,
      orbBg: DesignTokens.peach,
      orbFg: DesignTokens.peachDeep,
      gradient: [Color(0xFFFFF0E8), Color(0xFFFFF8F3)],
    ),
    _Slide(
      title: 'Academic risk radar',
      body:
          'Attendance and quiz signals combine into clear alerts so advisors can step in early — before finals.',
      icon: Icons.health_and_safety_rounded,
      orbBg: DesignTokens.lilac,
      orbFg: DesignTokens.lilacDeep,
      gradient: [Color(0xFFF1EBFF), Color(0xFFF8F5FF)],
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppPrefsKeys.onboardingComplete, true);
    if (!mounted) return;
    context.go('/auth/welcome');
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: slide.gradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.85),
                        foregroundColor: DesignTokens.ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      ),
                      onPressed: _finish,
                      child: const Text('Skip', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: DesignTokens.heroOrb(s.orbBg, s.orbFg),
                            child: Icon(s.icon, size: 72, color: s.orbFg),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: DesignTokens.ink,
                                  height: 1.15,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.body,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: DesignTokens.ink.withValues(alpha: 0.62),
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? DesignTokens.skyDeep : Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                      gradient: const LinearGradient(
                        colors: [DesignTokens.skyDeep, Color(0xFF6BA3FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: DesignTokens.skyDeep.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                        onTap: () async {
                          if (_index < _slides.length - 1) {
                            await _page.nextPage(
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutCubic,
                            );
                          } else {
                            await _finish();
                          }
                        },
                        child: Center(
                          child: Text(
                            _index < _slides.length - 1 ? 'Next' : 'Get started',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
