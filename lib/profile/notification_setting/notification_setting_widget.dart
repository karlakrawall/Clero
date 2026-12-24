import '/backend/push_notifications/push_notifications.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// The switch on the profile page that turns push notifications on or off
/// for this phone. The phone asks for permission only when it is turned on.
class NotificationSettingWidget extends StatefulWidget {
  const NotificationSettingWidget({
    super.key,
    required this.notifications,
    required this.uid,
  });

  final PushNotifications notifications;
  final String uid;

  @override
  State<NotificationSettingWidget> createState() =>
      _NotificationSettingWidgetState();
}

class _NotificationSettingWidgetState extends State<NotificationSettingWidget> {
  bool _isOn = false;
  bool _isBusy = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var isOn = false;
    try {
      isOn = await widget.notifications.isOn(widget.uid);
    } catch (e) {
      debugPrint('Reading the notification setting failed: $e');
    }
    _finish(isOn);
  }

  Future<void> _change(bool turnOn) async {
    setState(() {
      _isOn = turnOn;
      _isBusy = true;
    });
    if (!turnOn) {
      await widget.notifications.turnOff(widget.uid);
      _finish(false);
      return;
    }
    try {
      final allowed = await widget.notifications.turnOn(widget.uid);
      _finish(
        allowed,
        message: allowed
            ? null
            : 'Notifications are blocked. Allow them for Clero in your phone\'s settings.',
      );
    } catch (e) {
      debugPrint('Turning notifications on failed: $e');
      _finish(
        false,
        message:
            'Notifications couldn\'t be turned on. Check your connection and try again.',
      );
    }
  }

  void _finish(bool isOn, {String? message}) {
    if (!mounted) {
      return;
    }
    setState(() {
      _isOn = isOn;
      _isBusy = false;
    });
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SizedBox(
        height: 50.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Notifications',
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    fontFamily: 'Manrope',
                    color: Colors.black,
                    fontSize: 16.0,
                    letterSpacing: 0.0,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Switch.adaptive(
              value: _isOn,
              onChanged: _isBusy ? null : _change,
              activeColor: const Color(0xFF9B51E0),
            ),
          ],
        ),
      ),
    );
  }
}
