import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'forgot_email_sent_model.dart';
export 'forgot_email_sent_model.dart';

class ForgotEmailSentWidget extends StatefulWidget {
  const ForgotEmailSentWidget({super.key});

  static String routeName = 'ForgotEmailSent';
  static String routePath = '/emailPasswordSent';

  @override
  State<ForgotEmailSentWidget> createState() => _ForgotEmailSentWidgetState();
}

class _ForgotEmailSentWidgetState extends State<ForgotEmailSentWidget> {
  late ForgotEmailSentModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ForgotEmailSentModel());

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
      title: 'Email sent',
      help:
          'In a few minutes, you will receive an email to create a new password. After that you can log in.',
      isCentered: true,
      children: [
        const SizedBox(height: 24.0),
        CleroButton(
          text: 'Login',
          onPressed: () async =>
              context.goWithoutAnimation(LoginWidget.routeName),
        ),
      ],
    );
  }
}
