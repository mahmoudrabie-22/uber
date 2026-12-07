import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_cubit.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_state.dart';

/// A brand new account picks how it will use the app. The choice is saved
/// on the user document and decides which app opens from then on.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RoleCubit, RoleState>(
      listener: (context, state) {
        if (state.status == RoleStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == RoleStatus.loading;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xxxl),

                  Text('How do you want to use the app?',
                      style: AppTypography.headline),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    'You can change this later from your account.',
                    style: AppTypography.caption,
                  ),

                  const SizedBox(height: AppSpacing.xxxl),

                  _RoleCard(
                    title: 'Passenger',
                    subtitle: 'Request rides',
                    icon: Icons.person_outline,
                    isLoading: isLoading,
                    onTap: () {
                      context.read<RoleCubit>().selectRole(passengerRole);
                    },
                  ),

                  const SizedBox(height: AppSpacing.md),

                  _RoleCard(
                    title: 'Driver',
                    subtitle: 'Give rides and earn',
                    icon: Icons.local_taxi_outlined,
                    isLoading: isLoading,
                    onTap: () {
                      context.read<RoleCubit>().selectRole(driverRole);
                    },
                  ),

                  if (isLoading) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isLoading,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isLoading;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: isLoading ? null : onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.accent, size: 22),
          ),

          const SizedBox(width: AppSpacing.lg),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.title),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.textMuted,
            size: 14,
          ),
        ],
      ),
    );
  }
}
