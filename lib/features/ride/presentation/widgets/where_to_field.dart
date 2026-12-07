import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';

/// The "Where to?" row on Home. Tapping it opens the destination sheet.
class WhereToField extends StatelessWidget {
  const WhereToField({super.key, required this.onTap, this.destination});

  final VoidCallback onTap;

  /// Shown instead of the hint when a destination is already chosen.
  final String? destination;

  @override
  Widget build(BuildContext context) {
    final text = destination;
    final empty = text == null || text.isEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    empty ? 'Where to?' : text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: empty
                        ? AppTypography.body.copyWith(
                            color: AppColors.textMuted,
                          )
                        : AppTypography.bodyStrong,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textMuted,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
