import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';

/// The bar that floats over the driver map: the verification badge, the
/// amount he made today and the settings button.
class DriverTopBar extends StatelessWidget {
  const DriverTopBar({
    super.key,
    required this.amountLabel,
    this.onBadgeTap,
    this.onSettingsTap,
  });

  final String amountLabel;
  final VoidCallback? onBadgeTap;
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          AppRoundButton(
            icon: Icons.verified_user,
            light: true,
            onPressed: onBadgeTap,
            tooltip: 'Account and documents',
          ),
          const Spacer(),
          AppAmountPill(amount: amountLabel, onTap: onBadgeTap),
          const Spacer(),
          AppRoundButton(
            icon: Icons.tune,
            onPressed: onSettingsTap,
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }
}
