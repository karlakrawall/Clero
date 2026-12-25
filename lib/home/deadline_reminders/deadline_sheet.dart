import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_notice.dart';
import '/components/clero_radio_row.dart';
import '/components/clero_sheet.dart';
import '/components/clero_switch_row.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'deadline_reminder.dart';

/// Shows a shared deadline and lets the user get notified before it.
class DeadlineSheet extends StatefulWidget {
  const DeadlineSheet({super.key, required this.deadline, this.push});

  final DeadlinesRecord deadline;

  /// Null when this build does not offer push notifications.
  final PushNotifications? push;

  @override
  State<DeadlineSheet> createState() => _DeadlineSheetState();
}

class _DeadlineSheetState extends State<DeadlineSheet> {
  late ReminderMode? _mode = widget.deadline.reminderOf(currentUserDocument);
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (_mode != null) {
      unawaited(_checkPush());
    }
  }

  Future<void> _checkPush() async {
    final push = widget.push;
    if (push == null) {
      return;
    }
    try {
      if (!await push.isOn(currentUserUid)) {
        _show('Notifications are off on this phone. Turn them on in Profile.');
      }
    } catch (e) {
      debugPrint('Reading the notification setting failed: $e');
    }
  }

  void _change(BuildContext context, ReminderMode? mode) {
    setState(() {
      _mode = mode;
      _problem = null;
    });
    const SheetEntryChanged().dispatch(context);
  }

  /// Saves the choice and closes the sheet. If this phone can't show
  /// notifications, the page below says so.
  Future<void> _save() async {
    final mode = _mode;
    if (mode != widget.deadline.reminderOf(currentUserDocument)) {
      try {
        // Without a connection, this never ends, but the app has the choice.
        await widget.deadline.setReminder(mode).timeout(
              const Duration(seconds: 3),
              onTimeout: () {},
            );
      } catch (e) {
        debugPrint('Saving the reminder failed: $e');
        _show('This couldn’t be saved. Please try again.');
        return;
      }
    }
    final problem = mode == null ? null : await _turnOnPush();
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    if (problem != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  /// Asks for permission, if the phone has not been asked yet. Returns what to
  /// tell the user if it does not work.
  Future<String?> _turnOnPush() async {
    final push = widget.push;
    if (push == null) {
      return null;
    }
    try {
      if (await push.isOn(currentUserUid) ||
          await push.turnOn(currentUserUid)) {
        return null;
      }
      return 'Your choice is saved, but notifications are blocked. Allow them '
          'for Clero in your phone’s settings.';
    } catch (e) {
      debugPrint('Turning notifications on failed: $e');
      return 'Your choice is saved, but notifications couldn’t be turned on. '
          'Try again in Profile.';
    }
  }

  void _show(String problem) {
    if (mounted) {
      setState(() => _problem = problem);
    }
  }

  String get _explanation =>
      _mode == ReminderMode.once && widget.deadline.isTooLateToSend()
          ? 'The last day is too close for a message, but you see the deadline '
              'under the bell on Home.'
          : 'You are notified 3 days before the last day. You can switch it '
              'off here or under the bell on Home.';

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    return CleroSheet(
      icon: Icons.event_rounded,
      title: widget.deadline.title,
      button: CleroButton(text: 'Save', onPressed: _save),
      children: [
        Builder(builder: _choices),
        Text(
          _explanation,
          textAlign: TextAlign.center,
          style: CleroText.help,
        ),
        if (problem != null)
          CleroNotice(icon: Icons.info_outline_rounded, text: problem),
      ],
    );
  }

  Widget _choices(BuildContext context) => CleroCard(
        rows: [
          CleroDetailRow(
            'Last day',
            widget.deadline.lastDay() ?? 'No new date yet',
          ),
          CleroSwitchRow(
            title: 'Get notified',
            value: _mode != null,
            onChanged: (isOn) =>
                _change(context, isOn ? ReminderMode.once : null),
          ),
          if (_mode != null && widget.deadline.repeatsMonthly)
            for (final mode in ReminderMode.values)
              CleroRadioRow(
                title: mode.title,
                isSelected: _mode == mode,
                onTap: () => _change(context, mode),
              ),
        ],
      );
}
