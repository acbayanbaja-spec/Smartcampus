import 'package:flutter/material.dart';

import '../core/theme/design_tokens.dart';

/// Card with subtle press-scale when [onTap] is non-null.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
    lowerBound: 0,
    upperBound: 1,
  );

  late final Animation<double> _scale = Tween<double>(begin: 1, end: 0.985).animate(
    CurvedAnimation(parent: _press, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(DesignTokens.radiusMd);
    final box = AnimatedBuilder(
      animation: _scale,
      builder: (context, child) => Transform.scale(scale: _scale.value, child: child),
      child: Container(
        decoration: BoxDecoration(
          color: widget.color ?? Colors.white,
          borderRadius: radius,
          boxShadow: DesignTokens.softShadow(context),
        ),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (widget.onTap == null) return box;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTapDown: (_) => _press.forward(),
        onTapCancel: () => _press.reverse(),
        onTap: () {
          _press.reverse();
          widget.onTap?.call();
        },
        splashColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
        child: box,
      ),
    );
  }
}
