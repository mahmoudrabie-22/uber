import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';

/// A round icon button used on top of a map and in the top bars.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.light = false,
    this.size = 44,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  /// White circle with a dark icon, for buttons that sit on the map.
  final bool light;

  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: light ? AppColors.white : AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.45,
            color: light ? AppColors.black : AppColors.textPrimary,
          ),
        ),
      ),
    );

    if (tooltip == null) return button;

    return Tooltip(message: tooltip!, child: button);
  }
}

/// The bar at the top of a pushed screen: back button, title, actions.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.onBack,
    this.actions = const [],
    this.showBack = true,
  });

  final String? title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          if (showBack)
            AppRoundButton(
              icon: Icons.arrow_back,
              light: false,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          if (title != null) ...[
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title!, style: AppTypography.title)),
          ] else
            const Spacer(),
          ...actions,
        ],
      ),
    );
  }
}
