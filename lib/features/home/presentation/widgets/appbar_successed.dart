import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class AppBarSuccessed extends StatelessWidget {
  const AppBarSuccessed({
    super.key,
    this.onTap,
    required this.address,
  });

  final void Function()? onTap;
  final String address;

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
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Text(
                address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: myGrayFont, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Transform.rotate(
            angle: math.pi / 180 * 270,
            child: Icon(Icons.arrow_back_ios, color: myGrayFont, size: 16),
          ),
          const Spacer(),
          Icon(Icons.notifications, color: myGrayFont, size: 16),
          Text('Inbox', style: TextStyle(color: myGrayFont, fontSize: 14)),
        ],
      ),
    );
  }
}