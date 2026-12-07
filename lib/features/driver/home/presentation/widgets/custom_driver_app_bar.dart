import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class CustomDriverAppBar extends StatelessWidget {
  const CustomDriverAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: myVeryDarkGray,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'EGP 0.00',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: myVeryDarkGray,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Icon(Icons.settings, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
