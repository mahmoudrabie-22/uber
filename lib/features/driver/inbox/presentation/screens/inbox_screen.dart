import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';

/// One row in the inbox.
class InboxMessage {
  const InboxMessage({
    required this.title,
    required this.body,
    required this.age,
    this.unread = false,
  });

  final String title;
  final String body;
  final String age;
  final bool unread;
}

/// Messages and notifications.
///
/// The app does not send any of these yet, so the list is sample content
/// and the screen says so. When notifications exist, this list is replaced
/// by the real one without changing the layout.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  bool _notifications = false;

  static const List<InboxMessage> _messages = [
    InboxMessage(
      title: 'Welcome to the driver app',
      body: 'Your account is ready. Go online to receive your first trip.',
      age: '2m',
      unread: true,
    ),
    InboxMessage(
      title: 'Keep your documents up to date',
      body: 'Add your licence, registration and insurance in Documents.',
      age: '1h',
      unread: true,
    ),
    InboxMessage(
      title: 'How earnings work',
      body: 'Every completed trip adds its fare to your wallet balance.',
      age: '3h',
    ),
    InboxMessage(
      title: 'Safety toolkit',
      body: 'Share your trip and keep your trusted contacts one tap away.',
      age: '1d',
    ),
    InboxMessage(
      title: 'Set a destination',
      body: 'Heading somewhere? Only receive trips that start along the way.',
      age: '2d',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _notifications ? const <InboxMessage>[] : _messages;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showBack)
              const AppTopBar(title: 'Inbox')
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  0,
                ),
                child: Text('Inbox', style: AppTypography.headline),
              ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  AppChip(
                    label: 'Messages',
                    selected: !_notifications,
                    onTap: () => setState(() => _notifications = false),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: 'Notifications',
                    selected: _notifications,
                    onTap: () => setState(() => _notifications = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: items.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.notifications_none,
                      title: 'Nothing here yet',
                      message:
                          'Trip alerts and account notifications will appear '
                          'in this tab.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.sm,
                        AppSpacing.screen,
                        AppSpacing.xxxl,
                      ),
                      itemCount: items.length + 1,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        if (index == items.length) {
                          return const Padding(
                            padding: EdgeInsets.only(top: AppSpacing.lg),
                            child: AppPlaceholderNote(
                              text: 'Sample messages, not sent by the app yet',
                            ),
                          );
                        }

                        return _row(items[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(InboxMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mail_outline,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message.title, style: AppTypography.subtitle),
                const SizedBox(height: 2),
                Text(message.body, style: AppTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            children: [
              Text(message.age, style: AppTypography.micro),
              if (message.unread) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
