import '/auth/firebase_auth/auth_util.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Asks the user to switch notifications on if they are off on this phone. If
/// the phone blocks them, it leads to the settings. Does nothing if [push] is
/// null, because this build has no push notifications then.
Future<void> askForNotifications(
  BuildContext context,
  PushNotifications? push,
) async {
  if (push == null) {
    return;
  }
  final uid = currentUserUid;
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (await push.isOn(uid) || !context.mounted) {
      return;
    }
    final switchOn = await _ask(
      context,
      title: 'Switch on notifications?',
      text: 'They are off on this phone. Without them, you only see your '
          'reminders under the bell on Home.',
      confirm: 'Switch on',
    );
    if (!switchOn || await push.turnOn(uid) || !context.mounted) {
      return;
    }
    // Only an iPhone opens its settings with a link.
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      _tell(
          messenger, 'Allow notifications for Clero in your phone’s settings.');
      return;
    }
    final openSettings = await _ask(
      context,
      title: 'Notifications are blocked',
      text: 'Allow notifications for Clero in the settings of your iPhone.',
      confirm: 'Open settings',
    );
    if (openSettings) {
      push.turnOnWhenAllowed(uid);
      await launchUrl(Uri.parse('app-settings:'));
    }
  } catch (e) {
    debugPrint('Turning notifications on failed: $e');
    _tell(
      messenger,
      'Notifications couldn’t be switched on. Try again in Profile.',
    );
  }
}

void _tell(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String text,
  required String confirm,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CleroColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: CleroText.sectionTitle),
        content: Text(text, style: CleroText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Not now',
              style: CleroText.bodyBold.copyWith(color: CleroColors.slate),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirm,
              style: CleroText.bodyBold.copyWith(color: CleroColors.violet),
            ),
          ),
        ],
      ),
    ) ??
    false;
