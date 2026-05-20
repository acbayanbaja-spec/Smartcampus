import 'package:flutter/material.dart';

/// Pastel “learning app” palette inspired by premium course UIs.
abstract final class DesignTokens {
  static const radiusLg = 28.0;
  static const radiusMd = 20.0;
  static const radiusSm = 14.0;

  static const sky = Color(0xFFE8F1FF);
  static const skyDeep = Color(0xFF4B8BFF);
  static const peach = Color(0xFFFFF0E8);
  static const peachDeep = Color(0xFFFF8A5C);
  static const lilac = Color(0xFFF1EBFF);
  static const lilacDeep = Color(0xFF9B7CF8);
  static const mint = Color(0xFFE8FBF3);
  static const mintDeep = Color(0xFF3CC79A);
  static const canvas = Color(0xFFF5F7FC);
  static const ink = Color(0xFF1B2340);

  static List<BoxShadow> softShadow(BuildContext context) {
    return [
      BoxShadow(
        color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
        blurRadius: 24,
        offset: const Offset(0, 12),
      ),
    ];
  }

  static BoxDecoration heroOrb(Color bg, Color icon) {
    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radiusLg),
      boxShadow: [
        BoxShadow(
          color: icon.withValues(alpha: 0.18),
          blurRadius: 32,
          offset: const Offset(0, 16),
        ),
      ],
    );
  }
}
