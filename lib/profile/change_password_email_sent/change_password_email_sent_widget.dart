import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'change_password_email_sent_model.dart';
export 'change_password_email_sent_model.dart';

class ChangePasswordEmailSentWidget extends StatefulWidget {
  const ChangePasswordEmailSentWidget({super.key});

  static String routeName = 'ChangePasswordEmailSent';
  static String routePath = '/ChangePasswordEmailSent';

  @override
  State<ChangePasswordEmailSentWidget> createState() =>
      _ChangePasswordEmailSentWidgetState();
}

class _ChangePasswordEmailSentWidgetState
    extends State<ChangePasswordEmailSentWidget> {
  late ChangePasswordEmailSentModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ChangePasswordEmailSentModel());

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
          text: 'Go Back',
          onPressed: () async =>
              context.goWithoutAnimation(ProfileWidget.routeName),
        ),
      ],
    );
  }
}
