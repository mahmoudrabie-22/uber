import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/ride/business_logic/fare/fare_calculator.dart';

/// Short answers about how the app works. The fare numbers are read from
/// the same place the app charges from, so they cannot drift apart.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topics = <(String, String)>[
      (
        'How the fare is worked out',
        'Every trip is ${FareCalculator.baseFare.toStringAsFixed(0)} EGP plus '
            '${FareCalculator.perKilometer.toStringAsFixed(1)} EGP per km plus '
            '${FareCalculator.perMinute.toStringAsFixed(1)} EGP per minute, '
            'rounded up to the next 5 EGP. No trip is under '
            '${FareCalculator.minimumFare.toStringAsFixed(0)} EGP.',
      ),
      (
        'Going online',
        'The switch on Home puts you online and writes your position so '
            'passengers nearby can be matched to you. Going offline stops new '
            'requests; a trip you are already driving keeps going.',
      ),
      (
        'Trip steps',
        'Accept a request, drive to the pickup, tap "I arrived at pickup", '
            'start the trip when the passenger is in the car, and end it at '
            'the drop-off. The passenger sees every step as you do.',
      ),
      (
        'Cancelling a trip',
        'A trip can be cancelled before it starts. The passenger can cancel '
            'until the trip starts; after that the trip has to be finished.',
      ),
      (
        'Earnings',
        'Your wallet adds the fare of every completed trip. Payouts to a bank '
            'account are not connected yet, so the balance stays in the app.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Help center'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                itemCount: topics.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final topic = topics[index];

                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(topic.$1, style: AppTypography.subtitle),
                        const SizedBox(height: AppSpacing.sm),
                        Text(topic.$2, style: AppTypography.caption),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
