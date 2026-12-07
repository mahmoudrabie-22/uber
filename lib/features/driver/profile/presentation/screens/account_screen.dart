import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_avatar.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/data/models/driver_profile.dart';
import 'package:uber/features/driver/profile/presentation/screens/documents_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/help_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/vehicle_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The driver's account: who he is, his documents and the help pages.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverProfileCubit, DriverProfileState>(
      builder: (context, state) {
        final rides = context.watch<RideHistoryCubit>().state.rides;
        final trips = rides
            .where((ride) => ride.status == RideStatus.completed)
            .length;

        return AccountView(
          profile: state.profile,
          trips: trips,
          isLoading: state.isLoading,
        );
      },
    );
  }
}

class AccountView extends StatelessWidget {
  const AccountView({
    super.key,
    required this.profile,
    this.trips = 0,
    this.isLoading = false,
  });

  final DriverProfile? profile;
  final int trips;
  final bool isLoading;

  void _documentSheet(BuildContext context, String name) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSheetHeader(title: name),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Uploading documents is not built into the app yet. Your '
            'documents are checked by the account team, and this row will '
            'show the real status once uploads are added.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.xl),
          const AppPlaceholderNote(text: 'Status shown here is sample data'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Account'),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.sm,
                        AppSpacing.screen,
                        AppSpacing.xxxl,
                      ),
                      children: [
                        AppCard(
                          child: Row(
                            children: [
                              AppAvatar(
                                name: driver?.displayName ?? 'Driver',
                                size: 52,
                              ),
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
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Documents', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              _documentRow(
                                context,
                                "Driver's license",
                                const AppTag(label: 'Pending'),
                              ),
                              const Divider(),
                              _documentRow(
                                context,
                                'Vehicle registration',
                                const AppTag(
                                  label: 'Pending',
                                  tone: AppTagTone.warning,
                                ),
                              ),
                              const Divider(),
                              _documentRow(
                                context,
                                'Vehicle insurance',
                                const AppTag(label: 'Pending'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const AppPlaceholderNote(
                          text: 'Document checks are sample data',
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Help', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              AppListTile(
                                icon: Icons.help_outline,
                                title: 'Help center',
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const HelpScreen(),
                                  ),
                                ),
                              ),
                              const Divider(),
                              AppListTile(
                                icon: Icons.directions_car_outlined,
                                title: 'Vehicle',
                                subtitle: driver?.vehicle.display,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const VehicleScreen(),
                                  ),
                                ),
                              ),
                              const Divider(),
                              AppListTile(
                                icon: Icons.description_outlined,
                                title: 'Documents',
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const DocumentsScreen(),
                                  ),
                                ),
                              ),
                            ],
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

  Widget _documentRow(BuildContext context, String title, Widget tag) {
    return AppListTile(
      title: title,
      subtitle: 'Status not connected yet',
      trailing: tag,
      showChevron: false,
      onTap: () => _documentSheet(context, title),
    );
  }
}
