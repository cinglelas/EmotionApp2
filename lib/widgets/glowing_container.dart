import 'package:flutter/material.dart';

/// A rounded container with neon gradient fill and diffused glow.
class GlowingContainer extends StatelessWidget {
  final Widget child;
  final List<Color> gradientColors;
  final double radius;
  final EdgeInsetsGeometry padding;

  const GlowingContainer({
    super.key,
    required this.child,
    required this.gradientColors,
    this.radius = 50,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.4),
            blurRadius: 40,
            spreadRadius: 8,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: gradientColors.last.withOpacity(0.3),
            blurRadius: 60,
            spreadRadius: 14,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

