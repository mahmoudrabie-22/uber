import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/core/constants/colors.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_cubit.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_state.dart';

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
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == RoleStatus.loading;

        return Scaffold(
          backgroundColor: const Color(0xff161616),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),

                  const Text(
                    'How do you want to use the app?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 32),

                  _RoleCard(
                    title: 'Passenger',
                    subtitle: 'Request rides',
                    icon: Icons.person_outline,
                    isLoading: isLoading,
                    onTap: () {
                      context.read<RoleCubit>().selectRole(passengerRole);
                    },
                  ),

                  const SizedBox(height: 16),

                  _RoleCard(
                    title: 'Driver',
                    subtitle: 'Give rides',
                    icon: Icons.local_taxi_outlined,
                    isLoading: isLoading,
                    onTap: () {
                      context.read<RoleCubit>().selectRole(driverRole);
                    },
                  ),

                  if (isLoading) ...[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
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
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: myDarkGray,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: myGrayFont, size: 32),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: myGrayFont,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    subtitle,
                    style: const TextStyle(color: myGrayFont, fontSize: 12),
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, color: myGrayFont, size: 16),
          ],
        ),
      ),
    );
  }
}
