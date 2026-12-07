import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/home/presentation/screens/set_destination_screen.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/presentation/screens/documents_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/help_screen.dart';
import 'package:uber/features/driver/safety/presentation/widgets/safety_toolkit_sheet.dart';

/// Settings behind the button in the driver top bar. Every row here does
/// something real.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openLocationSettings(BuildContext context) async {
    try {
      await Geolocator.openAppSettings();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone settings')),
      );
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Sign out?', style: AppTypography.title),
          content: const Text(
            'You will need to sign in again to go online and take trips.',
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
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<DriverProfileCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        AppListTile(
                          icon: Icons.flag_outlined,
                          title: 'Set destination',
                          subtitle: 'Only receive trips along your way',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SetDestinationScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.shield_outlined,
                          title: 'Safety toolkit',
                          onTap: () => showSafetyToolkitSheet(context),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.my_location,
                          title: 'Location permission',
                          subtitle: 'Opens your phone settings',
                          onTap: () => _openLocationSettings(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        AppListTile(
                          icon: Icons.description_outlined,
                          title: 'Documents',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DocumentsScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.help_outline,
                          title: 'Help center',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const HelpScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: 'Sign out',
                    variant: AppButtonVariant.danger,
                    onPressed: () => _confirmSignOut(context),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Text(
                      'Uber clone 1.0.0',
                      style: AppTypography.micro,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
