import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/data/models/driver_profile.dart';
import 'package:uber/features/driver/profile/presentation/screens/account_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/documents_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/vehicle_screen.dart';

/// The "Get started" checklist a driver sees before his first trip. The
/// profile and car steps are real; the document steps need the upload
/// flow that the app does not have yet, and they say so.
class DriverGetStartedScreen extends StatelessWidget {
  const DriverGetStartedScreen({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverProfileCubit, DriverProfileState>(
      builder: (context, state) {
        final profile = state.profile;

        return DriverGetStartedView(
          profile: profile,
          onContinue: () async {
            await context.read<DriverProfileCubit>().completeOnboarding();

            onDone?.call();
          },
        );
      },
    );
  }
}

class DriverGetStartedView extends StatelessWidget {
  const DriverGetStartedView({
    super.key,
    required this.profile,
    required this.onContinue,
  });

  final DriverProfile? profile;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final driver = profile;

    final profileDone = (driver?.name ?? '').trim().isNotEmpty;
    final vehicleDone = driver?.vehicle.isComplete ?? false;

    final doneCount = [profileDone, vehicleDone].where((done) => done).length;
    const total = 5;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(
              title: 'Get started',
              showBack: false,
              actions: [
                TextButton(
                  onPressed: onContinue,
                  child: const Text('Skip'),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                children: [
                  Text(
                    'Complete these steps to start working',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: doneCount / total,
                      minHeight: 6,
                      backgroundColor: AppColors.surfaceHigh,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('$doneCount of $total steps done', style: AppTypography.micro),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        AppListTile(
                          icon: Icons.person_outline,
                          title: 'Your name',
                          subtitle: profileDone
                              ? (driver?.name ?? '')
                              : 'Add your name to your account',
                          trailing: profileDone
                              ? const AppTag(
                                  label: 'Done',
                                  tone: AppTagTone.success,
                                )
                              : const AppTag(
                                  label: 'To do',
                                  tone: AppTagTone.warning,
                                ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AccountScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.directions_car_outlined,
                          title: 'Your car',
                          subtitle: vehicleDone
                              ? driver!.vehicle.display
                              : 'Add the car the passenger will look for',
                          trailing: vehicleDone
                              ? const AppTag(
                                  label: 'Done',
                                  tone: AppTagTone.success,
                                )
                              : const AppTag(
                                  label: 'To do',
                                  tone: AppTagTone.warning,
                                ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const VehicleScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.badge_outlined,
                          title: "Driver's license",
                          subtitle: 'Upload is not built yet',
                          trailing: const AppTag(label: 'Pending'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DocumentsScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.description_outlined,
                          title: 'Vehicle registration',
                          subtitle: 'Upload is not built yet',
                          trailing: const AppTag(label: 'Pending'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DocumentsScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        AppListTile(
                          icon: Icons.verified_user_outlined,
                          title: 'Vehicle insurance',
                          subtitle: 'Upload is not built yet',
                          trailing: const AppTag(label: 'Pending'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DocumentsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Document uploads and background checks are not part of '
                    'the app yet, so those steps stay pending.',
                    style: AppTypography.micro,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                AppSpacing.lg,
              ),
              child: AppButton(
                label: 'Continue',
                onPressed: onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
