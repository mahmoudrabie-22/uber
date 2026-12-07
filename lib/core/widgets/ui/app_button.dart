import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';

/// Which colour a button carries.
enum AppButtonVariant {
  /// The main action on a screen: a white pill with black text.
  primary,

  /// A second, coloured call to action, used for Accept.
  accent,

  /// A quieter action sitting next to a primary one.
  secondary,

  /// A text-only action.
  ghost,

  /// A destructive action.
  danger,
}

enum AppButtonSize { large, medium, small }

/// The one button of the app. Every screen uses it so heights, radii and
/// colours stay the same everywhere.
///
/// A button with no [onPressed] is drawn disabled. When [disabledReason]
/// is set, tapping it says why, so nothing on a screen is a silent dead
/// control.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.disabledReason,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;

  /// Shown in a snack bar when the button is disabled and the user taps it.
  final String? disabledReason;

  bool get _isEnabled => onPressed != null && !isLoading;

  double get _height {
    switch (size) {
      case AppButtonSize.large:
        return 54;
      case AppButtonSize.medium:
        return 46;
      case AppButtonSize.small:
        return 38;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppButtonSize.large:
        return 16;
      case AppButtonSize.medium:
        return 15;
      case AppButtonSize.small:
        return 13;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.xl);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.lg);
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: AppSpacing.md);
    }
  }

  Color get _background {
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.white;
      case AppButtonVariant.accent:
        return AppColors.accent;
      case AppButtonVariant.secondary:
        return AppColors.surfaceAlt;
      case AppButtonVariant.ghost:
        return Colors.transparent;
      case AppButtonVariant.danger:
        return AppColors.dangerSoft;
    }
  }

  Color get _foreground {
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.black;
      case AppButtonVariant.accent:
        return AppColors.white;
      case AppButtonVariant.secondary:
        return AppColors.textPrimary;
      case AppButtonVariant.ghost:
        return AppColors.textSecondary;
      case AppButtonVariant.danger:
        return AppColors.danger;
    }
  }

  void _showDisabledReason(BuildContext context) {
    final reason = disabledReason;

    if (reason == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(reason)));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _isEnabled;
    final foreground = enabled ? _foreground : AppColors.textMuted;

    final button = SizedBox(
      height: _height,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? _background : AppColors.surfaceAlt,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.surfaceAlt,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          padding: _padding,
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? SizedBox(
                width: _fontSize + 4,
                height: _fontSize + 4,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: _fontSize + 4, color: foreground),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _fontSize,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(trailingIcon, size: _fontSize + 4, color: foreground),
                  ],
                ],
              ),
      ),
    );

    final sized = expand
        ? SizedBox(width: double.infinity, child: button)
        : button;

    if (!enabled && disabledReason != null) {
      return GestureDetector(
        onTap: () => _showDisabledReason(context),
        behavior: HitTestBehavior.opaque,
        child: sized,
      );
    }

    return sized;
  }
}
