import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/launcher.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';

/// The safety toolkit: one real action (calling the emergency number) and
/// the tools that still need backend support, each saying what it needs.
Future<void> showSafetyToolkitSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    child: const _SafetyToolkit(),
  );
}

class _SafetyToolkit extends StatelessWidget {
  const _SafetyToolkit();

  static const String _emergencyNumber = '122';

  void _notBuilt(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$what is not built into the app yet')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSheetHeader(
          title: 'Safety toolkit',
          subtitle: 'Tools to help you stay safe on every trip',
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _tile(
                context,
                icon: Icons.emergency_outlined,
                label: 'Emergency call',
                subtitle: 'Opens the dialler on $_emergencyNumber',
                color: AppColors.danger,
                onTap: () => Launcher.call(context, _emergencyNumber),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _tile(
                context,
                icon: Icons.share_location_outlined,
                label: 'Share trip',
                subtitle: 'Needs a live trip link',
                color: AppColors.accent,
                onTap: () => _notBuilt(context, 'Trip sharing'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _tile(
                context,
                icon: Icons.contacts_outlined,
                label: 'Trusted contacts',
                subtitle: 'Needs saved contacts',
                onTap: () => _notBuilt(context, 'Trusted contacts'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _tile(
                context,
                icon: Icons.mic_none,
                label: 'Record audio',
                subtitle: 'Needs audio capture',
                onTap: () => _notBuilt(context, 'Audio recording'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _tile(
                context,
                icon: Icons.report_gmailerrorred_outlined,
                label: 'Report an issue',
                subtitle: 'Needs a support inbox',
                onTap: () => _notBuilt(context, 'Reporting'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _tile(
                context,
                icon: Icons.health_and_safety_outlined,
                label: 'Safety tips',
                subtitle: 'Check the rider and the car',
                onTap: () => _notBuilt(context, 'The tips page'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Always check the plate number before the passenger gets in, keep '
          'the trip in the app, and call $_emergencyNumber if you feel '
          'unsafe.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Close',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      color: AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 24, color: color ?? AppColors.textPrimary),
              const SizedBox(height: AppSpacing.md),
              Text(label, style: AppTypography.bodyStrong),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTypography.micro),
            ],
          ),
        ),
      ),
    );
  }
}
