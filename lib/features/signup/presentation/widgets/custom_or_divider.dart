import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';

class CustomOrDivider extends StatelessWidget {
  const CustomOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(height: 12, thickness: 1, color: AppColors.border),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            'or',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: Divider(height: 12, thickness: 1, color: AppColors.border),
        ),
      ],
    );
  }
}
