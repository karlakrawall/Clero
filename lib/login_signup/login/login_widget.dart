import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/components/clero_text_field.dart';
import '/components/clero_text_link.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'login_model.dart';
export 'login_model.dart';

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  static String routeName = 'login';
  static String routePath = '/login';

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  late LoginModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LoginModel());

    _model.emailAddressTextController ??= TextEditingController();
    _model.emailAddressFocusNode ??= FocusNode();

    _model.passwordTextController ??= TextEditingController();
    _model.passwordFocusNode ??= FocusNode();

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
      title: 'Welcome back!',
      children: [
        CleroTextField(
          label: 'Email address',
          hint: 'abcd@swiss.com',
          controller: _model.emailAddressTextController,
          focusNode: _model.emailAddressFocusNode,
          autofillHints: [AutofillHints.email],
          error: _model.showWarningTextEmail
              ? 'Please enter a valid Swiss email address'
              : null,
          onChanged: (_) => EasyDebounce.debounce(
            '_model.emailAddressTextController',
            Duration(milliseconds: 2000),
            () async {
              _model.showWarningTextEmail = false;
              safeSetState(() {});
            },
          ),
        ),
        const SizedBox(height: 16.0),
        CleroTextField(
          label: 'Password',
          controller: _model.passwordTextController,
          focusNode: _model.passwordFocusNode,
          autofillHints: [AutofillHints.password],
          isHidden: !_model.passwordVisibility,
          onToggleHidden: () => safeSetState(
            () => _model.passwordVisibility = !_model.passwordVisibility,
          ),
          error: _model.showWarningTextPassword
              ? 'Please enter your password'
              : null,
          onChanged: (_) => EasyDebounce.debounce(
            '_model.passwordTextController',
            Duration(milliseconds: 2000),
            () async {
              _model.showWarningTextPassword = false;
              safeSetState(() {});
            },
          ),
        ),
        const SizedBox(height: 8.0),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CleroTextLink(
            text: 'Forgot your password?',
            link: '  Click here.',
            onTap: () =>
                context.goWithoutAnimation(ForgotPasswordWidget.routeName),
          ),
        ),
        const SizedBox(height: 16.0),
        CleroButton(text: 'Log In', onPressed: _logIn),
        const SizedBox(height: 24.0),
        Center(
          child: CleroTextLink(
            text: 'Don\'t have an account? ',
            link: '  Sign Up.',
            onTap: () =>
                context.goWithoutAnimation(CreateAccount1Widget.routeName),
          ),
        ),
      ],
    );
  }

  Future<void> _logIn() async {
    _model.showWarningTextEmail =
        _model.emailAddressTextController.text.trim().isEmpty;
    _model.showWarningTextPassword = _model.passwordTextController.text.isEmpty;
    safeSetState(() {});
    if (_model.showWarningTextEmail || _model.showWarningTextPassword) {
      return;
    }

    GoRouter.of(context).prepareAuthEvent();

    final user = await authManager.signInWithEmail(
      context,
      _model.emailAddressTextController.text,
      _model.passwordTextController.text,
    );
    if (user == null) {
      return;
    }

    // Unverified emails are allowed in for now: email verification is not
    // fully set up yet.
    context.goNamedAuth(DashboardWidget.routeName, context.mounted);
  }
}
