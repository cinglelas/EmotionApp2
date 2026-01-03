import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Elegant iOS-style card with subtle shadow and optional gradient accent
class ElegantCard extends StatelessWidget {
  final Widget child;
  final List<Color>? gradientColors;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool hasShadow;
  final Color? backgroundColor;

  const ElegantCard({
    super.key,
    required this.child,
    this.gradientColors,
    this.radius = 16,
    this.padding = const EdgeInsets.all(20),
    this.hasShadow = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isGradient = gradientColors != null && gradientColors!.isNotEmpty;
    
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isGradient ? null : (backgroundColor ?? AppColors.cardBackground),
        gradient: isGradient
            ? LinearGradient(
                colors: gradientColors!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: isGradient 
                      ? gradientColors!.first.withOpacity(0.25)
                      : Colors.black.withOpacity(0.04),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
                if (isGradient)
                  BoxShadow(
                    color: gradientColors!.last.withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 0,
                    offset: const Offset(0, 8),
                  ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// Elegant iOS-style button
class ElegantButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final List<Color>? gradientColors;
  final bool isOutlined;
  final double radius;
  final EdgeInsetsGeometry padding;

  const ElegantButton({
    super.key,
    required this.label,
    required this.onTap,
    this.gradientColors,
    this.isOutlined = false,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? AppGradients.high;
    
    if (isOutlined) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: colors.first,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.title.copyWith(
              color: colors.first,
            ),
          ),
        ),
      );
    }
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

