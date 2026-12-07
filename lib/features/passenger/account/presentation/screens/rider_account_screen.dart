import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_avatar.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/features/ride/business_logic/fare/fare_calculator.dart';

/// The passenger's account: who is signed in, how the fare works, sign out.
class RiderAccountScreen extends StatelessWidget {
  const RiderAccountScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Sign out?', style: AppTypography.title),
        content: const Text(
          'You will need to sign in again to request a ride.',
          style: AppTypography.caption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay signed in'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Sign out',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Passenger';
    final phone = user?.phoneNumber ?? '';
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.xl,
            AppSpacing.screen,
            AppSpacing.xxxl,
          ),
          children: [
            Text('Account', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Row(
                children: [
                  AppAvatar(name: name, size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: AppTypography.title),
                        if (phone.isNotEmpty)
                          Text(phone, style: AppTypography.caption),
                        if (email.isNotEmpty)
                          Text(email, style: AppTypography.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How the fare works', style: AppTypography.title),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Every ride is '
                    '${FareCalculator.baseFare.toStringAsFixed(0)} EGP plus '
                    '${FareCalculator.perKilometer.toStringAsFixed(1)} EGP per '
                    'km plus '
                    '${FareCalculator.perMinute.toStringAsFixed(1)} EGP per '
                    'minute, rounded up to the next 5 EGP. No ride is under '
                    '${FareCalculator.minimumFare.toStringAsFixed(0)} EGP.',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.secondary,
              onPressed: () => _confirmSignOut(context),
            ),
          ],
        ),
      ),
    );
  }
}
