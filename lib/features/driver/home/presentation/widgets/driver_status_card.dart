import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';

/// The card at the bottom of the driver home while no trip is running:
/// the online switch when he is offline, and the "you're online" line with
/// a pause button when he is online.
class DriverStatusCard extends StatelessWidget {
  const DriverStatusCard({
    super.key,
    required this.isOnline,
    required this.isBusy,
    required this.onToggleOnline,
    this.statusLine,
  });

  final bool isOnline;
  final bool isBusy;
  final ValueChanged<bool> onToggleOnline;

  /// Extra line under the title, such as a destination filter note.
  final String? statusLine;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: isOnline ? _online(context) : _offline(context),
      ),
    );
  }

  Widget _handle() {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }

  Widget _offline(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _handle(),
        Text("You're offline", style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Go online to start receiving trip requests',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.textMuted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('Offline', style: AppTypography.bodyStrong),
              const Spacer(),
              Text('Tap to go online', style: AppTypography.caption),
              const SizedBox(width: AppSpacing.sm),
              Switch(
                value: false,
                onChanged: isBusy ? null : (value) => onToggleOnline(value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _online(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _handle(),
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("You're online", style: AppTypography.headline),
                  const SizedBox(height: 2),
                  Text(
                    statusLine ?? 'Finding trips near you',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Material(
              color: AppColors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: isBusy ? null : () => onToggleOnline(false),
                child: const SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(Icons.pause, color: AppColors.black, size: 26),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The big blue GO button drawn over the map while the driver is offline.
class DriverGoButton extends StatelessWidget {
  const DriverGoButton({super.key, required this.onPressed, this.isBusy = false});

  final VoidCallback onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: ElevatedButton(
        onPressed: isBusy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.5),
          shape: const CircleBorder(),
          elevation: 0,
        ),
        child: isBusy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : const Text(
                'GO',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
      ),
    );
  }
}
