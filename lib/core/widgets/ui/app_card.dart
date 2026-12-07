import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';

/// A dark card with a soft shadow, used for every grouped block on a
/// screen: the ride request, the earnings summary, a list of rows.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = AppRadius.md,
    this.margin,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final EdgeInsetsGeometry? margin;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: showShadow ? AppColors.cardShadow : null,
      ),
      child: child,
    );

    final withMargin = margin == null
        ? content
        : Padding(padding: margin!, child: content);

    if (onTap == null) return withMargin;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: withMargin,
      ),
    );
  }
}
