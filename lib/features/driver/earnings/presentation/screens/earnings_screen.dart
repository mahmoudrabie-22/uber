import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_stat.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/earnings/presentation/widgets/weekly_chart.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/earnings/earnings_summary.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The earnings tab: the week's total, the chart, and the money waiting
/// to be paid out. Every number comes from the driver's completed rides.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideHistoryCubit, RideHistoryState>(
      builder: (context, state) {
        return EarningsView(
          rides: state.rides,
          isLoading: state.isLoading,
          errorMessage: state.errorMessage,
          showBack: showBack,
        );
      },
    );
  }
}

class EarningsView extends StatefulWidget {
  const EarningsView({
    super.key,
    required this.rides,
    this.isLoading = false,
    this.errorMessage,
    this.showBack = false,
  });

  final List<RideModel> rides;
  final bool isLoading;
  final String? errorMessage;
  final bool showBack;

  @override
  State<EarningsView> createState() => _EarningsViewState();
}

class _EarningsViewState extends State<EarningsView> {
  int _weeksBack = 0;
  int? _selectedDay;

  DateTime get _weekStart {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: now.weekday - 1));

    return monday.subtract(Duration(days: 7 * _weeksBack));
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
            'Your balance of ${Formatters.money(balance)} is what you have '
            'earned from completed trips. Sending it to a bank account needs '
            'a payment provider on the driver account, which is not set up '
            'in the app yet.',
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
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 7));

    final weekRides = EarningsSummary.inRange(
      widget.rides,
      start: weekStart,
      end: weekEnd,
    );

    final week = EarningsSummary.fromRides(weekRides);
    final allTime = EarningsSummary.fromRides(widget.rides);
    final days = EarningsSummary.weekByDay(weekRides, weekStart: weekStart);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showBack)
              AppTopBar(title: 'Earnings')
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  AppSpacing.sm,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Earnings', style: AppTypography.headline),
                ),
              ),
            Expanded(
              child: widget.errorMessage != null
                  ? AppErrorView(message: widget.errorMessage!)
                  : widget.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.sm,
                        AppSpacing.screen,
                        AppSpacing.xxxl,
                      ),
                      children: [
                        Row(
                          children: [
                            AppRoundButton(
                              icon: Icons.chevron_left,
                              size: 36,
                              onPressed: () => setState(() {
                                _weeksBack++;
                                _selectedDay = null;
                              }),
                            ),
                            Expanded(
                              child: Text(
                                Formatters.weekRange(
                                  weekStart,
                                  weekEnd.subtract(const Duration(days: 1)),
                                ),
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyStrong,
                              ),
                            ),
                            AppRoundButton(
                              icon: Icons.chevron_right,
                              size: 36,
                              onPressed: _weeksBack == 0
                                  ? null
                                  : () => setState(() {
                                      _weeksBack--;
                                      _selectedDay = null;
                                    }),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          Formatters.money(week.total),
                          style: AppTypography.display,
                        ),
                        Text('Total earnings', style: AppTypography.caption),
                        const SizedBox(height: AppSpacing.lg),
                        WeeklyChart(
                          days: days,
                          selectedIndex: _selectedDay,
                          onSelect: (index) =>
                              setState(() => _selectedDay = index),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                value: '${week.trips}',
                                label: 'Trips',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _StatCard(
                                value: Formatters.minutes(week.onlineMinutes),
                                label: 'Driving time',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _StatCard(
                                value: week.perHour == 0
                                    ? '-'
                                    : Formatters.money(week.perHour),
                                label: 'Per hour',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available balance',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      Formatters.money(allTime.total),
                                      style: AppTypography.display.copyWith(
                                        fontSize: 28,
                                      ),
                                    ),
                                  ),
                                  AppButton(
                                    label: 'Cash out',
                                    size: AppButtonSize.medium,
                                    expand: false,
                                    onPressed: () =>
                                        _cashOutSheet(context, allTime.total),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'From all your completed trips',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children: [
                              _moneyRow(
                                'Trip earnings',
                                week.tripEarnings,
                              ),
                              const Divider(),
                              _moneyRow('Boosts and promotions', week.boosts),
                              const Divider(),
                              _moneyRow('Tips', week.tips),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Row(
                          children: [
                            AppPlaceholderNote(
                              text: 'Tips and boosts are not recorded yet',
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moneyRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.body)),
          Text(Formatters.money(amount), style: AppTypography.bodyStrong),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: AppStat(value: value, label: label),
    );
  }
}
