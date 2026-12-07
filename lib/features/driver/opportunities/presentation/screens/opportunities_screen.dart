import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/home/presentation/screens/busy_areas_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/earnings/earnings_summary.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// Weekly goals and promotions. The trip progress is real; the bonuses
/// are not paid out by the app yet, and the screen says so.
class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  static const int weeklyGoal = 30;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideHistoryCubit, RideHistoryState>(
      builder: (context, state) {
        return OpportunitiesView(rides: state.rides);
      },
    );
  }
}

class OpportunitiesView extends StatelessWidget {
  const OpportunitiesView({super.key, required this.rides});

  final List<RideModel> rides;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));

    final weekRides = EarningsSummary.inRange(
      rides,
      start: weekStart,
      end: weekStart.add(const Duration(days: 7)),
    );

    final trips = weekRides.length;
    final goal = OpportunitiesScreen.weeklyGoal;
    final progress = (trips / goal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTopBar(title: 'Opportunities'),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: const [
                  AppChip(label: 'Quests', selected: true),
                  SizedBox(width: AppSpacing.sm),
                  AppChip(label: 'Boosts'),
                  SizedBox(width: AppSpacing.sm),
                  AppChip(label: 'Promotions'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                children: [
                  AppCard(
                    color: AppColors.accent,
                    borderColor: AppColors.accent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly goal',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Complete $goal trips',
                          style: AppTypography.headline.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'A goal to keep you driving this week',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.white.withValues(
                              alpha: 0.25,
                            ),
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Text(
                              '$trips of $goal trips',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${(goal - trips).clamp(0, goal)} to go',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Where the trips are', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'See the areas with open requests right now and '
                          'drive towards them.',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: 'View map',
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.medium,
                          expand: false,
                          icon: Icons.map_outlined,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const BusyAreasScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const AppPlaceholderNote(
                    text: 'Bonuses and promotions are not paid out yet',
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
