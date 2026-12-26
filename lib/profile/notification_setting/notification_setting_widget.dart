import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_switch_row.dart';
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
  late bool _isOn = widget.notifications.wasOn(widget.uid) ?? false;
  late bool _isLoaded = widget.notifications.wasOn(widget.uid) != null;
  late bool _isBusy = !_isLoaded;
  bool _wasChanged = false;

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
    // The user may have been faster.
    if (!_wasChanged) {
      _finish(isOn);
    }
  }

  Future<void> _change(bool turnOn) async {
    setState(() {
      _wasChanged = true;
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
      _isLoaded = true;
      _isBusy = false;
    });
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => CleroSwitchRow(
        // Starts anew once the setting is loaded, instead of sliding to on.
        key: ValueKey(_isLoaded),
        title: 'Notifications',
        value: _isOn,
        onChanged: _isBusy ? null : _change,
      );
}
