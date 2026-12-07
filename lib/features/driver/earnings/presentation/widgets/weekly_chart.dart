import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/features/ride/business_logic/earnings/earnings_summary.dart';

/// The seven bars of the earnings week. The busiest day is picked by
/// default so the chart always has a value on screen.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({
    super.key,
    required this.days,
    this.selectedIndex,
    this.onSelect,
  });

  final List<DailyEarnings> days;
  final int? selectedIndex;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();

    final maxAmount = days
        .map((day) => day.amount)
        .fold<double>(0, (a, b) => a > b ? a : b);

    final tallest = maxAmount == 0
        ? 0
        : days.indexWhere((day) => day.amount == maxAmount);

    final active = selectedIndex ?? tallest;

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: Center(
            child: Text(
              Formatters.money(days[active].amount),
              style: AppTypography.micro.copyWith(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(days.length, (index) {
              final day = days[index];
              final ratio = maxAmount == 0 ? 0.0 : day.amount / maxAmount;
              final height = 14 + (ratio * 84);

              return Expanded(
                child: GestureDetector(
                  onTap: onSelect == null ? null : () => onSelect!(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        height: height,
                        decoration: BoxDecoration(
                          color: index == active
                              ? AppColors.textPrimary
                              : AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        Formatters.weekdayLetter(day.day),
                        style: AppTypography.micro.copyWith(
                          color: index == active
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
