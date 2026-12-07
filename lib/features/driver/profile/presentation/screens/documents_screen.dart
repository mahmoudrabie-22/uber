import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_list_tile.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';

/// The documents a driver has to keep valid. The app has no upload or
/// review backend yet, so every row says so instead of pretending a
/// document was checked.
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  static const List<(String, String)> _documents = [
    ('Driver\'s license', 'Needed to take passengers'),
    ('Vehicle registration', 'The car has to be registered to you'),
    ('Vehicle insurance', 'Valid insurance for the car'),
  ];

  void _explain(BuildContext context, String name) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSheetHeader(title: name),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Document uploads are not built into the app yet. Nothing is '
            'checked automatically, so this row stays at Pending until the '
            'upload and review flow exists.',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.xl),
          const AppPlaceholderNote(text: 'Not connected to a review system'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Documents'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < _documents.length; i++) ...[
                          if (i != 0) const Divider(),
                          AppListTile(
                            icon: Icons.description_outlined,
                            title: _documents[i].$1,
                            subtitle: _documents[i].$2,
                            trailing: const AppTag(
                              label: 'Pending',
                              tone: AppTagTone.warning,
                            ),
                            showChevron: false,
                            onTap: () => _explain(context, _documents[i].$1),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const AppPlaceholderNote(
                    text: 'Uploads and checks are not built yet',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Why documents matter', style: AppTypography.title),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'A passenger should be able to see that the driver '
                          'and the car are checked. Until the upload flow is '
                          'built, the app shows the car you saved and your '
                          'name, and nothing more.',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
