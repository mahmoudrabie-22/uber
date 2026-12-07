import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';

/// A selectable pill used for filters: All / Completed / Canceled.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final background = selected ? AppColors.white : AppColors.surfaceAlt;
    final foreground = selected ? AppColors.black : AppColors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: foreground),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which colour a small status tag carries.
enum AppTagTone { neutral, success, warning, danger, accent }

/// A small status label: Valid, Expiring, Pending, Verified.
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    this.tone = AppTagTone.neutral,
  });

  final String label;
  final AppTagTone tone;

  Color get _background {
    switch (tone) {
      case AppTagTone.neutral:
        return AppColors.surfaceHigh;
      case AppTagTone.success:
        return AppColors.successSoft;
      case AppTagTone.warning:
        return AppColors.warningSoft;
      case AppTagTone.danger:
        return AppColors.dangerSoft;
      case AppTagTone.accent:
        return AppColors.accentSoft;
    }
  }

  Color get _foreground {
    switch (tone) {
      case AppTagTone.neutral:
        return AppColors.textSecondary;
      case AppTagTone.success:
        return AppColors.success;
      case AppTagTone.warning:
        return AppColors.warning;
      case AppTagTone.danger:
        return AppColors.danger;
      case AppTagTone.accent:
        return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The pill that shows an amount over the map: "EGP 126.00".
class AppAmountPill extends StatelessWidget {
  const AppAmountPill({
    super.key,
    required this.amount,
    this.light = true,
    this.onTap,
  });

  final String amount;

  /// White pill with black text, the way the mockup draws it.
  final bool light;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: light ? AppColors.white : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: light ? AppColors.white : AppColors.border,
            ),
            boxShadow: AppColors.softShadow,
          ),
          child: Text(
            amount,
            style: TextStyle(
              color: light ? AppColors.black : AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
