import '/components/clero_detail_page.dart';
import '/components/clero_navigation.dart';
import '/nav_bar_pages/dashboard/dashboard_widget.dart';
import 'package:flutter/material.dart';
import 'notification_list.dart';

/// The page with the notifications on a phone.
class NotificationsWidget extends StatelessWidget {
  const NotificationsWidget({super.key});

  static String routeName = 'Notifications';
  static String routePath = '/notifications';

  @override
  Widget build(BuildContext context) => CleroDetailPage(
        title: 'Notifications',
        onBack: () => context.closePage(DashboardWidget.routeName),
        children: const [NotificationList()],
      );
}
