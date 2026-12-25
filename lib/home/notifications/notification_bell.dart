import '/components/clero_icon_button.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'notification_dot.dart';
import 'notifications_builder.dart';
import 'notifications_widget.dart';

/// Opens the notifications: in the drawer of the page if it has one, otherwise
/// on their own page. It has a dot while there are new ones.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  void _open(BuildContext context) {
    final page = Scaffold.of(context);
    if (page.hasEndDrawer) {
      page.openEndDrawer();
    } else {
      context.openPage(NotificationsWidget.routeName);
    }
  }

  @override
  Widget build(BuildContext context) => NotificationsBuilder(
        builder: (context, notifications,
            {required seen, required isComplete, required deadlines}) {
          final hasNew = seen != null &&
              notifications.any((item) => !seen.contains(item.key));
          return Stack(
            children: [
              CleroIconButton(
                icon: Icons.notifications_none_rounded,
                label: hasNew ? 'Notifications, new' : 'Notifications',
                color: CleroColors.violet,
                onPressed: () => _open(context),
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
