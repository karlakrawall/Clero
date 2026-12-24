import '/components/clero_navigation.dart';
import '/auth/firebase_auth/email_verification.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_text_link.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'email_verification_sent_model.dart';
export 'email_verification_sent_model.dart';

class EmailVerificationSentWidget extends StatefulWidget {
  const EmailVerificationSentWidget({super.key});

  static String routeName = 'EmailVerificationSent';
  static String routePath = '/emailVerificationSent';

  @override
  State<EmailVerificationSentWidget> createState() =>
      _EmailVerificationSentWidgetState();
}

class _EmailVerificationSentWidgetState
    extends State<EmailVerificationSentWidget> {
  late EmailVerificationSentModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EmailVerificationSentModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CleroFormPage(
      scaffoldKey: scaffoldKey,
      title: 'Verify your email',
      help:
          'Open the link we send to your email address, then come back here. It can take a few minutes, and it may land in spam.',
      isCentered: true,
      children: [
        const SizedBox(height: 24.0),
        CleroButton(
          text: 'I\'ve verified my email',
          onPressed: () async {
            final verified = await checkEmailVerified();
            if (!context.mounted) {
              return;
            }
            if (verified == true) {
              context.goWithoutAnimation(DashboardWidget.routeName);
              return;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    verified == null
                        ? 'We could not check your email. Please try again.'
                        : 'Your email is not verified yet. Please open the link in the email first.',
                  ),
                ),
              );
          },
        ),
        const SizedBox(height: 12.0),
        CleroTextLink(
          link: 'Resend verification link',
          onTap: _sending
              ? null
              : () async {
                  safeSetState(() => _sending = true);
                  await sendVerificationEmail(context);
                  safeSetState(() => _sending = false);
                },
        ),
        CleroTextLink(
          text: 'Verify later',
          onTap: () => context.goWithoutAnimation(DashboardWidget.routeName),
        ),
      ],
    );
  }
}
