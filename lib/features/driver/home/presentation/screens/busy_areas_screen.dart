import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_state.dart';
import 'package:uber/features/driver/home/business_logic/models/busy_area.dart';
import 'package:uber/features/driver/home/presentation/widgets/flutter_map_full_screen.dart';

/// The areas with open requests, drawn on the map and listed under it.
/// Everything here comes from the live open requests, nothing is invented.
class BusyAreasScreen extends StatefulWidget {
  const BusyAreasScreen({super.key});

  @override
  State<BusyAreasScreen> createState() => _BusyAreasScreenState();
}

class _BusyAreasScreenState extends State<BusyAreasScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    final cubit = context.read<BusyAreasCubit>();

    cubit.start();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _focus(BusyArea area) {
    _mapController.move(area.center, 14);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusyAreasCubit, BusyAreasState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned.fill(
                child: FlutterMapFullScreen(
                  controller: _mapController,
                  busyAreas: state.areas,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: const AppTopBar(title: 'Busy areas'),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.lg),
                    ),
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Busy areas near you',
                            style: AppTypography.title,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Live open requests from passengers',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (state.isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: AppLoading(message: 'Loading requests...'),
                            )
                          else if (state.errorMessage != null)
                            AppErrorView(
                              message: state.errorMessage!,
                              compact: true,
                            )
                          else if (state.isEmpty)
                            const AppEmptyState(
                              icon: Icons.map_outlined,
                              title: 'No open requests right now',
                              message:
                                  'When passengers ask for a trip, the area '
                                  'they are waiting in shows up here.',
                              compact: true,
                            )
                          else
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 240),
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: state.areas.length,
                                separatorBuilder: (_, _) => const Divider(),
                                itemBuilder: (context, index) {
                                  final area = state.areas[index];

                                  return AppListTile(
                                    icon: Icons.local_fire_department_outlined,
                                    title: area.name,
                                    subtitle: area.requestsLabel,
                                    onTap: () => _focus(area),
                                  );
                                },
                              ),
                            ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A compact strip that shows the busiest area on the home map.
class BusyAreaStrip extends StatelessWidget {
  const BusyAreaStrip({super.key, required this.area});

  final BusyArea area;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '${area.name} · ${area.requestsLabel}',
            style: AppTypography.micro.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
