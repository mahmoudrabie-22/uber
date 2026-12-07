import 'package:flutter/material.dart';

import 'package:uber/core/constants/colors.dart';

/// The "Where to?" row on Home. Tapping it opens the destination sheet.
class WhereToField extends StatelessWidget {
  const WhereToField({super.key, required this.onTap, this.destination});

  final VoidCallback onTap;

  /// Shown instead of the hint when a destination is already chosen.
  final String? destination;

  @override
  Widget build(BuildContext context) {
    final text = destination;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
              child: Text(
                text == null || text.isEmpty ? 'Where to?' : text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: text == null || text.isEmpty ? myGrayFont : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),

            Icon(Icons.arrow_forward_ios, color: myGrayFont, size: 16),
          ],
        ),
      ),
    );
  }
}
