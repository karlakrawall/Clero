import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'change_password_model.dart';
export 'change_password_model.dart';

class ChangePasswordWidget extends StatefulWidget {
  const ChangePasswordWidget({super.key});

  static String routeName = 'ChangePassword';
  static String routePath = '/changePassword';

  @override
  State<ChangePasswordWidget> createState() => _ChangePasswordWidgetState();
}

class _ChangePasswordWidgetState extends State<ChangePasswordWidget> {
  late ChangePasswordModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ChangePasswordModel());

    _model.emailAddressTextController ??= TextEditingController();
    _model.emailAddressFocusNode ??= FocusNode();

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
      title: 'Change Password',
      help:
          'We will send you an email with a link to reset your password, please enter the email associated with your account below.',
      onBack: () => context.goWithoutAnimation(ProfileWidget.routeName),
      children: [
        CleroTextField(
          label: 'Your email address...',
          hint: 'Enter your email...',
          controller: _model.emailAddressTextController,
          focusNode: _model.emailAddressFocusNode,
          autofillHints: [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 24.0),
        CleroButton(
          text: 'Send Link',
          onPressed: () async {
            if (_model.emailAddressTextController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Email required!')),
              );
              return;
            }
            await authManager.resetPassword(
              email: _model.emailAddressTextController.text,
              context: context,
            );
            context.goWithoutAnimation(ChangePasswordEmailSentWidget.routeName);
          },
        ),
      ],
    );
  }
}
