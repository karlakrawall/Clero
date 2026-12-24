import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/components/clero_notice.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'create_account1_model.dart';
export 'create_account1_model.dart';

class CreateAccount1Widget extends StatefulWidget {
  const CreateAccount1Widget({super.key});

  static String routeName = 'CreateAccount1';
  static String routePath = '/createAccount1';

  @override
  State<CreateAccount1Widget> createState() => _CreateAccount1WidgetState();
}

class _CreateAccount1WidgetState extends State<CreateAccount1Widget> {
  late CreateAccount1Model _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreateAccount1Model());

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
      title: 'Create an account',
      step: 'step 1/2',
      onBack: () => context.safePop(),
      children: [
        CleroTextField(
          label: 'Swiss email address',
          hint: 'abcd@swiss.com',
          controller: _model.emailAddressTextController,
          focusNode: _model.emailAddressFocusNode,
          autofillHints: [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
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
        const CleroNotice(
          icon: Icons.info_rounded,
          text:
              'You will receive a verification link from Clero to confirm your email address.',
        ),
        const SizedBox(height: 24.0),
        CleroButton(
          text: 'Continue',
          onPressed: () async {
            final email = _model.emailAddressTextController.text;
            if (functions.isValidSwissEmail(email)) {
              context.goWithoutAnimation(
                CreateAccount2Widget.routeName,
                queryParameters: {
                  'emailAddress': serializeParam(email, ParamType.String),
                }.withoutNulls,
              );
            } else {
              _model.showWarningTextEmail = true;
              safeSetState(() {});
            }
          },
        ),
      ],
    );
  }
}
