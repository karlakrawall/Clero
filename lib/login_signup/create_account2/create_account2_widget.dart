import '/auth/firebase_auth/auth_util.dart';
import '/auth/firebase_auth/email_verification.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/components/clero_notice.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'create_account2_model.dart';
export 'create_account2_model.dart';

class CreateAccount2Widget extends StatefulWidget {
  const CreateAccount2Widget({
    super.key,
    required this.emailAddress,
  });

  final String? emailAddress;

  static String routeName = 'CreateAccount2';
  static String routePath = '/createAccount2';

  @override
  State<CreateAccount2Widget> createState() => _CreateAccount2WidgetState();
}

class _CreateAccount2WidgetState extends State<CreateAccount2Widget> {
  late CreateAccount2Model _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateAccount2Model());

    _model.passwordTextController ??= TextEditingController();
    _model.passwordFocusNode ??= FocusNode();
    _model.passwordFocusNode!.addListener(() => safeSetState(() {}));
    _model.passwordConfirmTextController ??= TextEditingController();
    _model.passwordConfirmFocusNode ??= FocusNode();
    _model.passwordConfirmFocusNode!.addListener(() => safeSetState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warning = _model.showWarningTextPassword
        ? 'Incorrect password. Please try again'
        : null;
    return CleroFormPage(
      scaffoldKey: scaffoldKey,
      title: 'Create an account',
      step: 'step 2/2',
      onBack: () => context.goWithoutAnimation(CreateAccount1Widget.routeName),
      children: [
        CleroTextField(
          label: 'Password',
          controller: _model.passwordTextController,
          focusNode: _model.passwordFocusNode,
          autofillHints: [AutofillHints.password],
          isHidden: !_model.passwordVisibility,
          onToggleHidden: () => safeSetState(
            () => _model.passwordVisibility = !_model.passwordVisibility,
          ),
          error: warning,
          onChanged: (_) => EasyDebounce.debounce(
            '_model.passwordTextController',
            Duration(milliseconds: 2000),
            () async {
              _model.showWarningTextPassword = false;
              safeSetState(() {});
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4.0, 6.0, 4.0, 0.0),
          child: Text('Minimum length 6 characters', style: CleroText.caption),
        ),
        const SizedBox(height: 16.0),
        CleroTextField(
          label: 'Confirm Password',
          controller: _model.passwordConfirmTextController,
          focusNode: _model.passwordConfirmFocusNode,
          autofillHints: [AutofillHints.password],
          isHidden: !_model.passwordConfirmVisibility,
          onToggleHidden: () => safeSetState(
            () => _model.passwordConfirmVisibility =
                !_model.passwordConfirmVisibility,
          ),
          error: warning,
          onChanged: (_) => EasyDebounce.debounce(
            '_model.passwordConfirmTextController',
            Duration(milliseconds: 2000),
            () async {
              _model.showWarningTextPassword = false;
              safeSetState(() {});
            },
          ),
        ),
        const SizedBox(height: 16.0),
        CleroNotice(
          text:
              'By selecting Create Account, I agree to Clero\'s terms & conditions and privacy policy.',
          // Opened on top of this page, which keeps the email and passwords.
          onTap: () => context.pushNamed(
            TermsAndConditionsWidget.routeName,
            extra: withoutAnimation,
          ),
        ),
        const SizedBox(height: 24.0),
        CleroButton(text: 'Create Account', onPressed: _createAccount),
      ],
    );
  }

  Future<void> _createAccount() async {
    final password = _model.passwordTextController.text;
    final confirmedPassword = _model.passwordConfirmTextController.text;
    if (password == '' || confirmedPassword == '') {
      _model.showWarningTextPassword = true;
      safeSetState(() {});
      return;
    }

    GoRouter.of(context).prepareAuthEvent();
    if (password != confirmedPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Passwords don\'t match!')),
      );
      return;
    }

    final user = await authManager.createAccountWithEmail(
      context,
      widget.emailAddress!,
      password,
    );
    if (user == null) {
      return;
    }

    await UsersRecord.collection.doc(user.uid).update({
      ...createUsersRecordData(
        email: widget.emailAddress,
        privacyPolicy: true,
        agreeToTermsAndConditions: true,
      ),
      ...mapToFirestore(
        {
          'PPtimeStamp': FieldValue.serverTimestamp(),
          'TaCtimeStamp': FieldValue.serverTimestamp(),
        },
      ),
    });

    // The account exists by now, so go on even if the email fails. The link
    // can be resent from the next page.
    if (context.mounted) {
      await sendVerificationEmail(context, confirmWhenSent: false);
    }

    context.goNamedAuth(
      EmailVerificationSentWidget.routeName,
      context.mounted,
      extra: withoutAnimation,
    );
  }
}
