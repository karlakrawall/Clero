import '/components/clero_navigation.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'forgot_password_model.dart';
export 'forgot_password_model.dart';

class ForgotPasswordWidget extends StatefulWidget {
  const ForgotPasswordWidget({super.key});

  static String routeName = 'ForgotPassword';
  static String routePath = '/forgotPassword';

  @override
  State<ForgotPasswordWidget> createState() => _ForgotPasswordWidgetState();
}

class _ForgotPasswordWidgetState extends State<ForgotPasswordWidget> {
  late ForgotPasswordModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ForgotPasswordModel());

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
      title: 'Forgot Password',
      help:
          'We will send you an email with a link to reset your password, please enter the email associated with your account below.',
      onBack: () => context.closePage(LoginWidget.routeName),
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
          },
        ),
      ],
    );
  }
}
