import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class CustomSearchWidget extends StatelessWidget {
  const CustomSearchWidget({super.key, this.hintText = 'Where to?', required this.isLater});
  final String hintText;
  final bool isLater;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: myDarkGray,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: myGrayFont),
          const SizedBox(width: 16),

          Expanded(
            child: TextFormField(
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(color: myGrayFont, fontSize: 16),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              style: TextStyle(color: Colors.white, fontSize: 16),
              cursorColor: Colors.white,
            ),
          ),

          const SizedBox(width: 8),
          isLater
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  height: 36,
                  decoration: BoxDecoration(
                    color: myVeryDarkGray,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_month, color: myGrayFont),
                      const SizedBox(width: 6),
                      Text(
                        'Later',
                        style: TextStyle(color: myGrayFont, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }
}
