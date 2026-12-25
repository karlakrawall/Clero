import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// Marks a new notification.
class NotificationDot extends StatelessWidget {
  const NotificationDot({super.key, required this.borderColor});

  /// The color behind it, to set it off from an icon below.
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
        width: 12.0,
        height: 12.0,
        decoration: BoxDecoration(
          color: CleroColors.statusRed,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2.0),
        ),
      );
}
