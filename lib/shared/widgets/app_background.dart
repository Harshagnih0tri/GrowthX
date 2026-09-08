import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Decorative glow-blob backdrop used behind every screen's content.
/// Purely visual and stateless -- wrap a Scaffold's `body` with it to get
/// the app's signature vibrant-gradient-and-glow look everywhere.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(
          top: -90,
          right: -70,
          child: _GlowBlob(diameter: 280, color: AppColors.glowPurple, opacity: 0.30),
        ),
        const Positioned(
          bottom: -70,
          left: -70,
          child: _GlowBlob(diameter: 240, color: AppColors.glowCyan, opacity: 0.18),
        ),
        const Positioned(
          top: 260,
          left: -90,
          child: _GlowBlob(diameter: 200, color: AppColors.glowPink, opacity: 0.12),
        ),
        child,
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double diameter;
  final Color color;
  final double opacity;

  const _GlowBlob({
    required this.diameter,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
