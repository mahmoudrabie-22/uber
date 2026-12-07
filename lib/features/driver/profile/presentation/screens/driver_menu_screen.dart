import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_avatar.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/features/driver/inbox/presentation/screens/inbox_screen.dart';
import 'package:uber/features/driver/opportunities/presentation/screens/opportunities_screen.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/data/models/driver_profile.dart';
import 'package:uber/features/driver/profile/presentation/screens/account_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/documents_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/help_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/settings_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/vehicle_screen.dart';
import 'package:uber/features/driver/wallet/presentation/screens/wallet_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The last tab: who the driver is, and every other screen he needs.
class DriverMenuScreen extends StatelessWidget {
  const DriverMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverProfileCubit, DriverProfileState>(
      builder: (context, state) {
        final rides = context.watch<RideHistoryCubit>().state.rides;
        final trips = rides
            .where((ride) => ride.status == RideStatus.completed)
            .length;

        return DriverMenuView(
          profile: state.profile,
          trips: trips,
          isLoading: state.isLoading,
        );
      },
    );
  }
}

class DriverMenuView extends StatelessWidget {
  const DriverMenuView({
    super.key,
    required this.profile,
    this.trips = 0,
    this.isLoading = false,
  });

  final DriverProfile? profile;
  final int trips;
  final bool isLoading;

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<DriverProfileCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final driver = profile;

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
            AppCard(
              onTap: () => _push(context, const AccountScreen()),
              child: Row(
                children: [
                  AppAvatar(name: driver?.displayName ?? 'Driver', size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver?.displayName ?? 'Driver',
                          style: AppTypography.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '$trips completed trips',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _quickTile(
                    context,
                    icon: Icons.help_outline,
                    label: 'Help',
                    onTap: () => _push(context, const HelpScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _quickTile(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Wallet',
                    onTap: () => _push(context, const WalletScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _quickTile(
                    context,
                    icon: Icons.chat_bubble_outline,
                    label: 'Inbox',
                    onTap: () => _push(context, const InboxScreen(showBack: true)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  AppListTile(
                    icon: Icons.star_border,
                    title: 'Opportunities',
                    onTap: () => _push(context, const OpportunitiesScreen()),
                  ),
                  const Divider(),
                  AppListTile(
                    icon: Icons.person_outline,
                    title: 'Account',
                    onTap: () => _push(context, const AccountScreen()),
                  ),
                  const Divider(),
                  AppListTile(
                    icon: Icons.directions_car_outlined,
                    title: 'Vehicle',
                    subtitle: driver?.vehicle.display,
                    onTap: () => _push(context, const VehicleScreen()),
                  ),
                  const Divider(),
                  AppListTile(
                    icon: Icons.description_outlined,
                    title: 'Documents',
                    onTap: () => _push(context, const DocumentsScreen()),
                  ),
                  const Divider(),
                  AppListTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => _push(context, const SettingsScreen()),
                  ),
                  const Divider(),
                  AppListTile(
                    icon: Icons.add,
                    title: 'Invite drivers',
                    subtitle: 'Needs a referral link',
                    onTap: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Inviting drivers needs a referral link, which '
                              'the app does not create yet',
                            ),
                          ),
                        );
                    },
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
            const SizedBox(height: AppSpacing.lg),
            const AppPlaceholderNote(
              text: 'Ratings are not collected by the app yet',
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 24, color: AppColors.textPrimary),
              const SizedBox(height: AppSpacing.sm),
              Text(label, style: AppTypography.caption),
            ],
          ),
        ),
      ),
    );
  }
}
