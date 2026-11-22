import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/core/constants/colors.dart';

import 'dart:math' as math;

import 'package:uber/features/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/home/business_logic/location/location_state.dart';
import 'package:uber/features/home/presentation/widgets/appbar_successed.dart';
import 'package:uber/features/home/presentation/widgets/custom_appbar.dart';
import 'package:uber/features/home/presentation/widgets/custom_search_widget.dart';
import 'package:uber/features/home/presentation/widgets/header_items_for_you.dart';
import 'package:uber/features/home/presentation/widgets/items_for_you.dart';
import 'package:uber/features/home/presentation/widgets/skeleton_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String? address;
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<LocationCubit>().initializeLocation();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<LocationCubit>().isEnableLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationCubit, LocationState>(
      listener: (context, state) {
        if (state.status == LocationStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
        }
      },

      builder: (context, state) {
        final hasLocation = state.address != null && state.address!.isNotEmpty;

        final showSuccessAppBar = hasLocation;

        final showCustomAppBar =
            !hasLocation ||
            (state.isLocationStatusKnown && !state.isEnabledLocation);

        return _buildHomeContent([
          const SizedBox(height: 50),
          if (showCustomAppBar)
            CustomAppBar(
              onTap: () {
                context.read<LocationCubit>().handleLocationAction();
              },
            ),
          SizedBox(height: 16),
          if (showSuccessAppBar)
            AppBarSuccessed(
              onTap: () {
                showBottomSheet(context);
              },
            ),

          const SizedBox(height: 16),

          if (!hasLocation && state.status == LocationStatus.loading)
            const SkeletonWidget(),
        ]);
      },
    );
  }

  Future<dynamic> showBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Color(0xff161616),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          height: MediaQuery.of(context).size.height * 0.9,
          child: Column(
            children: [
              SizedBox(height: 16),
              Text(
                'Set Your Location',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: myGrayFont,
                ),
              ),
              SizedBox(height: 16),
              CustomSearchWidget(
                hintText: 'Search for a location',
                isLater: false,
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: myDarkGray,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.blueAccent,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Location',
                            style: TextStyle(
                              color: myGrayFont,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          BlocBuilder<LocationCubit, LocationState>(
                            builder: (context, state) {
                              return Text(
                                state.address ?? 'No saved location',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: myGrayFont,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(List<Widget> children) {
    return ListView(
      children: [
        ...children,
        SizedBox(height: 16),
        Image.asset('assets/images/uber_logo.png', width: 10, height: 25),
        SizedBox(height: 16),
        CustomSearchWidget(hintText: 'Where to?', isLater: true),
        SizedBox(height: 16),
        HeaderItemsForYou(),
        SizedBox(height: 16),
        ItemsForYou(),
      ],
    );
  }
}
