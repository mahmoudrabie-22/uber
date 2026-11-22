import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:uber/core/constants/colors.dart';

class ItemForYou extends StatelessWidget {
  const ItemForYou({super.key, required this.imagePath, required this.title});
  final String imagePath;
  final String title;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: myDarkGray,
            borderRadius: BorderRadius.circular(999),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Lottie.asset(
              imagePath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),
          ),
        ),
        SizedBox(height: 6),
        Text(title, style: TextStyle(color: myGrayFont, fontSize: 12)),
      ],
    );
  }
}
