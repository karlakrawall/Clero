import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_card.dart';
import '/components/clero_notice.dart';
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
  late bool _isChosen = widget.deadline.isChosenBy(currentUserDocument);
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (_isChosen) {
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

  void _change(bool isChosen) {
    setState(() {
      _isChosen = isChosen;
      _problem = null;
    });
    unawaited(_save(isChosen));
    if (isChosen) {
      unawaited(_turnOnPush());
    }
  }

  // Without a connection, this waits, but the app already has the choice.
  Future<void> _save(bool isChosen) async {
    try {
      await widget.deadline.choose(isChosen);
    } catch (e) {
      debugPrint('Saving the reminder failed: $e');
      if (mounted) {
        setState(() => _isChosen = !isChosen);
        _show('This couldn’t be saved. Please try again.');
      }
    }
  }

  /// Asks for permission, if the phone has not been asked yet.
  Future<void> _turnOnPush() async {
    final push = widget.push;
    if (push == null) {
      return;
    }
    try {
      if (!await push.isOn(currentUserUid) &&
          !await push.turnOn(currentUserUid)) {
        _show(
          'Notifications are blocked. Allow them for Clero in your phone’s '
          'settings.',
        );
      }
    } catch (e) {
      debugPrint('Turning notifications on failed: $e');
      _show(
        'Notifications couldn’t be turned on for this phone. Try again in '
        'Profile.',
      );
    }
  }

  void _show(String problem) {
    if (mounted) {
      setState(() => _problem = problem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline = widget.deadline;
    final problem = _problem;
    return CleroSheet(
      icon: Icons.event_rounded,
      title: deadline.title,
      children: [
        CleroCard(
          rows: [
            CleroDetailRow('Last day', deadline.lastDay() ?? 'No new date yet'),
            CleroSwitchRow(
              title: 'Get notified',
              value: _isChosen,
              onChanged: _change,
            ),
          ],
        ),
        Text(
          'You are notified 3 days before the last day'
          '${deadline.repeatsMonthly ? ', every month' : ''}. You can switch '
          'it off here or under the bell on Home.',
          textAlign: TextAlign.center,
          style: CleroText.help,
        ),
        if (problem != null)
          CleroNotice(icon: Icons.info_outline_rounded, text: problem),
      ],
    );
  }
}
