import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';
import 'package:uber/features/driver/home/presentation/widgets/custom_driver_app_bar.dart';

import 'package:uber/features/driver/home/presentation/widgets/flutter_map_full_screen.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_appbar.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff161616),
      body: Stack(
        children: [
          // Full screen map
          Positioned.fill(child: FlutterMapFullScreen()),
          Positioned(top: 20, left: 16, right: 16, child: CustomDriverAppBar()),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(top: 22, left: 16, right: 16),
              height: 200,
              decoration: const BoxDecoration(
                color: Color(0xff1C1C1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You\'re offline',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Go online to start receiving trip requests',
                    style: TextStyle(color: myGrayFont),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
