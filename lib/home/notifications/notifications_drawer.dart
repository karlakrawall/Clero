import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'notification_list.dart';

/// The notifications at the side of a tablet, with Home still in view.
class NotificationsDrawer extends StatelessWidget {
  const NotificationsDrawer({super.key});

  @override
  Widget build(BuildContext context) => Drawer(
        width: 420.0,
        semanticLabel: 'Notifications',
        backgroundColor: CleroColors.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.horizontal(
            start: Radius.circular(24.0),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding:
                    const EdgeInsetsDirectional.fromSTEB(24.0, 12.0, 12.0, 0.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Notifications', style: CleroText.cardTitle),
                    ),
                    CleroIconButton(
                      icon: Icons.close_rounded,
                      label: 'Close',
                      onPressed: () => Scaffold.of(context).closeEndDrawer(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20.0,
                    12.0,
                    20.0,
                    20.0 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  child: const NotificationList(),
                ),
              ),
            ],
          ),
        ),
      );
}
