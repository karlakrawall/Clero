import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_util.dart';

/// Sends the verification email to the signed-in user and tells them if that
/// fails. Returns whether Firebase accepted the request.
Future<bool> sendVerificationEmail(
  BuildContext context, {
  bool confirmWhenSent = true,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message;
  var sent = false;
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      message = 'Please log in to get a verification link.';
    } else {
      await user.sendEmailVerification();
      sent = true;
      if (confirmWhenSent) {
        message = 'Verification link sent. Please check your inbox and spam.';
      }
    }
  } on FirebaseAuthException catch (e) {
    message = switch (e.code) {
      'too-many-requests' =>
        'Too many attempts. Please wait a few minutes, then resend the link.',
      'network-request-failed' =>
        'No connection. Please check your internet, then resend the link.',
      _ => 'The verification email could not be sent. Please try again later.',
    };
  }
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
  return sent;
}

/// Asks Firebase whether the signed-in user has opened the verification link.
/// Returns null when that cannot be checked, for example without a connection.
Future<bool?> checkEmailVerified() async {
  try {
    await authManager.refreshUser();
  } on FirebaseAuthException {
    return null;
  }
  return FirebaseAuth.instance.currentUser?.emailVerified;
}
