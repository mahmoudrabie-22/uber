import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_state.dart';

class CustomSearchWidget extends StatefulWidget {
  const CustomSearchWidget({
    super.key,
    this.hintText = 'Where to?',
    required this.isLater,
    this.enableLocationSearch = false,
    this.onPlaceSelected,
  });

  final String hintText;
  final bool isLater;
  final bool enableLocationSearch;

  /// When set, tapping a result hands the place to this callback instead of
  /// saving it as the pickup location. Used by the destination sheet.
  final void Function(Map<String, dynamic> place)? onPlaceSelected;

  @override
  State<CustomSearchWidget> createState() => _CustomSearchWidgetState();
}

class _CustomSearchWidgetState extends State<CustomSearchWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _debounce;

  void _onSearchChanged(String query) {
    if (!widget.enableLocationSearch) return;

    _debounce?.cancel();

    if (query.trim().isEmpty) {
      context.read<LocationCubit>().searchPlaces('');
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<LocationCubit>().searchPlaces(query);
    });
  }

  Future<void> _selectPlace(Map<String, dynamic> place) async {
    final cubit = context.read<LocationCubit>();

    _debounce?.cancel();
    FocusScope.of(context).unfocus();

    // Destination mode: the caller decides what to do with the place.
    final onPlaceSelected = widget.onPlaceSelected;

    if (onPlaceSelected != null) {
      _controller.clear();
      cubit.searchPlaces('');
      onPlaceSelected(place);
      return;
    }

    final success = await cubit.saveOtherLocation(
      latitude: (place['latitude'] as num).toDouble(),
      longitude: (place['longitude'] as num).toDouble(),
      address: place['address'] as String,
    );

    if (!mounted) return;

    if (success) {
      cubit.searchPlaces('');

      // Close the Bottom Sheet after saving.
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: TextFormField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  cursorColor: Colors.white,
                ),
              ),

              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, child) {
                  if (value.text.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return IconButton(
                    onPressed: () {
                      _controller.clear();

                      if (widget.enableLocationSearch) {
                        context.read<LocationCubit>().searchPlaces('');
                      }
                    },
                    icon: Icon(Icons.close, color: AppColors.textSecondary),
                  );
                },
              ),

              if (widget.isLater)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_month, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        'Later',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        if (widget.enableLocationSearch)
          BlocBuilder<LocationCubit, LocationState>(
            builder: (context, state) {
              if (state.isSearching) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: CircularProgressIndicator(),
                );
              }

              if (state.searchError != null) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    state.searchError!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                );
              }

              if (state.searchResults.isEmpty) {
                return const SizedBox.shrink();
              }

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.3,
                ),
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: state.searchResults.length,
                  separatorBuilder: (_, _) => Divider(
                    color: AppColors.textSecondary.withValues(alpha: 0.2),
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final place = state.searchResults[index];

                    return ListTile(
                      leading: Icon(
                        Icons.location_on_outlined,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        place['address'] as String,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () => _selectPlace(place),
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}
