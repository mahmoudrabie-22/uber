import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/earnings/earnings_summary.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The wallet: the balance, how it will be paid out and the last
/// movements, all from the driver's completed trips.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideHistoryCubit, RideHistoryState>(
      builder: (context, state) {
        return WalletView(
          rides: state.rides,
          isLoading: state.isLoading,
          errorMessage: state.errorMessage,
        );
      },
    );
  }
}

class WalletView extends StatelessWidget {
  const WalletView({
    super.key,
    required this.rides,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<RideModel> rides;
  final bool isLoading;
  final String? errorMessage;

  void _payoutMethodSheet(BuildContext context) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetHeader(
            title: 'Payout method',
            subtitle: 'No payout method is connected.',
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Adding a bank account or a debit card needs a payment provider '
            'on the driver account. Until that is set up, earnings stay in '
            'the app and nothing is sent out automatically.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Close',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  void _cashOutSheet(BuildContext context, double balance) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetHeader(
            title: 'Cash out',
            subtitle: 'Payouts are not connected to this account yet.',
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '${Formatters.money(balance)} is what you have earned from '
            'completed trips so far.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Close',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = EarningsSummary.fromRides(rides);
    final completed = rides
        .where((ride) => ride.status == RideStatus.completed)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(title: 'Wallet'),
            Expanded(
              child: errorMessage != null
                  ? AppErrorView(message: errorMessage!)
                  : isLoading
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
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available balance',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                Formatters.money(summary.total),
                                style: AppTypography.display,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  AppButton(
                                    label: 'Cash out',
                                    size: AppButtonSize.medium,
                                    expand: false,
                                    onPressed: () =>
                                        _cashOutSheet(context, summary.total),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    'Instant pay',
                                    style: AppTypography.caption,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Payout method', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: AppListTile(
                            icon: Icons.credit_card,
                            title: 'No payout method connected',
                            subtitle: 'Earnings stay in the app',
                            onTap: () => _payoutMethodSheet(context),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Recent activity', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.sm),
                        if (completed.isEmpty)
                          const AppCard(
                            child: AppEmptyState(
                              icon: Icons.account_balance_wallet_outlined,
                              title: 'No movements yet',
                              message:
                                  'Each completed trip adds its fare to your '
                                  'balance.',
                              compact: true,
                            ),
                          )
                        else
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.xs,
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < completed.length; i++) ...[
                                  if (i != 0) const Divider(),
                                  _movementRow(completed[i]),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        const AppPlaceholderNote(
                          text: 'Automatic payouts are not set up yet',
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _movementRow(RideModel ride) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trip earnings', style: AppTypography.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  Formatters.rideDate(ride.completedAt ?? ride.createdAt),
                  style: AppTypography.micro,
                ),
              ],
            ),
          ),
          Text(
            '+${Formatters.money(ride.fare)}',
            style: AppTypography.bodyStrong.copyWith(
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
