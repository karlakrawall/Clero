import '/components/clero_icon_button.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'notification_dot.dart';
import 'notifications_builder.dart';
import 'notifications_widget.dart';

/// Opens the notifications. It has a dot while there are new ones.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) => NotificationsBuilder(
        builder: (context, notifications,
            {required seen, required isComplete}) {
          final hasNew = seen != null &&
              notifications.any((item) => !seen.contains(item.key));
          return Stack(
            children: [
              CleroIconButton(
                icon: Icons.notifications_none_rounded,
                label: hasNew ? 'Notifications, new' : 'Notifications',
                color: CleroColors.violet,
                onPressed: () =>
                    context.openPage(NotificationsWidget.routeName),
              ),
              if (hasNew)
                const PositionedDirectional(
                  top: 9.0,
                  end: 10.0,
                  child: IgnorePointer(
                    child: NotificationDot(borderColor: CleroColors.background),
                  ),
                ),
            ],
          );
        },
      );
}
