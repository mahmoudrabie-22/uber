import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key, this.onTap});
  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 10),
        color: myBrown,
        child: Row(
          children: [
            Icon(Icons.location_on_outlined, color: Colors.white),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Location sharing disabled. Tap to here enable',
                style: TextStyle(color: Colors.white),
              ),
            ),
            SizedBox(width: 16),
            Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}
