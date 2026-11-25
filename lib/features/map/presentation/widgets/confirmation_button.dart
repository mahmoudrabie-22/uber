import 'dart:ui';

import 'package:flutter/material.dart';

class ConfirmationButton extends StatelessWidget {
  const ConfirmationButton({
    super.key,
    required this.isSavingLocation,required this.confirmLocation,
  });

  final bool isSavingLocation;
  final void Function()? confirmLocation;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isSavingLocation
          ? null
          : confirmLocation,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: isSavingLocation
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black,
              ),
            )
          : Text(
              'Confirm Location',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}
