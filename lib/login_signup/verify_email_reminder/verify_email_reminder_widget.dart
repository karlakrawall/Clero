import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '/auth/firebase_auth/email_verification.dart';
import '/flutter_flow/flutter_flow_theme.dart';

/// Reminds a signed-in user to verify their email, without blocking anything.
/// Takes no space once the email is verified.
class VerifyEmailReminderWidget extends StatefulWidget {
  const VerifyEmailReminderWidget({super.key});

  @override
  State<VerifyEmailReminderWidget> createState() =>
      _VerifyEmailReminderWidgetState();
}

class _VerifyEmailReminderWidgetState extends State<VerifyEmailReminderWidget> {
  late final AppLifecycleListener _lifecycleListener;
  late bool _verified;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _verified = FirebaseAuth.instance.currentUser?.emailVerified ?? true;
    // The link opens outside the app, so check again when the user returns.
    _lifecycleListener = AppLifecycleListener(onResume: _refresh);
    _refresh();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_verified) {
      return;
    }
    final verified = await checkEmailVerified();
    if (mounted && verified == true) {
      setState(() => _verified = true);
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    await sendVerificationEmail(context);
    if (mounted) {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_verified) {
      return const SizedBox.shrink();
    }
    final textStyle = FlutterFlowTheme.of(context).bodyMedium.override(
          fontFamily: 'Manrope',
          color: Colors.black,
          letterSpacing: 0.0,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500.0),
        padding: const EdgeInsets.fromLTRB(16.0, 12.0, 8.0, 4.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: const Color(0xFFE6D8C8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Please verify your email address.', style: textStyle),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _sending ? null : _resend,
                child: Text(
                  'Resend link',
                  style: textStyle.copyWith(
                    color: const Color(0xFF9B51E0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
