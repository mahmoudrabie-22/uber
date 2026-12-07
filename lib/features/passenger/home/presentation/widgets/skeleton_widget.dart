import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber/core/constants/colors.dart';

class SkeletonWidget extends StatelessWidget {
  const SkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Shimmer.fromColors(
          baseColor: myBlack,
          highlightColor: Colors.grey.shade800,
          child: Container(
            width: 150,
            height: 30,
            decoration: BoxDecoration(
              color: myBlack,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        Shimmer.fromColors(
          baseColor: myBlack,
          highlightColor: Colors.grey.shade800,
          child: Container(
            width: 150,
            height: 30,
            decoration: BoxDecoration(
              color: myBlack,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}
