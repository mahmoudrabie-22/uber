import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class AppBarSuccessed extends StatelessWidget {
  const AppBarSuccessed({super.key, this.onTap});
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.blueAccent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: onTap,
            child: Text(
              'Current Location',
              style: TextStyle(color: myGrayFont, fontSize: 14),
            ),
          ),
          SizedBox(width: 8),
          Transform.rotate(
            angle: math.pi / 180 * 270, // Rotate the icon by 270 degrees
            child: Icon(Icons.arrow_back_ios, color: myGrayFont, size: 16),
          ),
          Spacer(),
          Icon(Icons.notifications, color: myGrayFont, size: 16),
          Text('Inbox', style: TextStyle(color: myGrayFont, fontSize: 14)),
        ],
      ),
    );
  }
}
