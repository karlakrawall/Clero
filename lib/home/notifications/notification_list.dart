import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_loading.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/deadline_reminders/chosen_deadlines.dart';
import 'package:flutter/material.dart';
import 'clero_notification.dart';
import 'notification_dot.dart';
import 'notifications_builder.dart';
import 'seen_notifications.dart';

/// Lists what the user has to act on, and the deadline reminders they chose.
class NotificationList extends StatefulWidget {
  const NotificationList({super.key});

  @override
  State<NotificationList> createState() => _NotificationListState();
}

class _NotificationListState extends State<NotificationList> {
  /// What the user had seen before this list opened. The rest keeps its dot
  /// until the list closes.
  Set<String>? _seenBefore;

  void _markAsSeen(
    List<CleroNotification> notifications,
    Set<String> seen, {
    required bool isComplete,
  }) {
    final keys = {
      for (final notification in notifications) notification.key,
      // The missing deadlines may have been seen before.
      if (!isComplete) ...seen,
    };
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => SeenNotifications.instance.save(currentUserUid, keys),
    );
  }

  @override
  Widget build(BuildContext context) => NotificationsBuilder(
        builder: (context, notifications,
            {required seen, required isComplete, required deadlines}) {
          if (seen != null) {
            _seenBefore ??= seen;
            _markAsSeen(notifications, seen, isComplete: isComplete);
          }
          if (notifications.isEmpty && !isComplete) {
            return const CleroLoading();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notifications.isEmpty)
                const _EmptyState()
              else
                CleroCard(
                  rows: [
                    for (final notification in notifications)
                      _NotificationRow(
                        notification,
                        isNew: _seenBefore?.contains(notification.key) == false,
                      ),
                  ],
                ),
              ChosenDeadlines(deadlines: deadlines),
            ],
          );
        },
      );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow(this.notification, {required this.isNew});

  final CleroNotification notification;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final sheet = notification.sheet;
    return InkWell(
      onTap: sheet == null ? null : () => showCleroSheet(context, sheet),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.0,
              height: 40.0,
              decoration: BoxDecoration(
                color: CleroColors.violetTint,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Icon(
                notification.icon,
                size: 24.0,
                color: CleroColors.violet,
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notification.title, style: CleroText.rowTitle),
                  const SizedBox(height: 2.0),
                  Text(notification.text, style: CleroText.help),
                  const SizedBox(height: 4.0),
                  Text(
                    toBeginningOfSentenceCase(notification.dueText),
                    style: CleroText.bodyBold,
                  ),
                ],
              ),
            ),
            if (isNew)
              Padding(
                padding:
                    const EdgeInsetsDirectional.only(start: 12.0, top: 6.0),
                child: Semantics(
                  label: 'New',
                  child:
                      const NotificationDot(borderColor: CleroColors.surface),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24.0, 96.0, 24.0, 24.0),
        child: Column(
          children: [
            Container(
              width: 112.0,
              height: 112.0,
              decoration: const BoxDecoration(
                color: CleroColors.violetTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 52.0,
                color: CleroColors.violet,
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              'You’re all caught up',
              textAlign: TextAlign.center,
              style: CleroText.sheetTitle,
            ),
            const SizedBox(height: 8.0),
            Text(
              'When a date on your Home page needs your attention, you will '
              'see it here. To get notified about a deadline, tap it on Home.',
              textAlign: TextAlign.center,
              style: CleroText.help,
            ),
          ],
        ),
      );
}
