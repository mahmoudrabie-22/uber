import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class HeaderItemsForYou extends StatelessWidget {
  const HeaderItemsForYou({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'For you',
            style: TextStyle(
              color: myGrayFont,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: myDarkGray,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(Icons.arrow_forward, color: myGrayFont),
          ),
        ],
      ),
    );
  }
}
