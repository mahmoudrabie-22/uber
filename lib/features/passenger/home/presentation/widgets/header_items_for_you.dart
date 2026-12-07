import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';

class HeaderItemsForYou extends StatelessWidget {
  const HeaderItemsForYou({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Text('For you', style: AppTypography.subtitle),
    );
  }
}
