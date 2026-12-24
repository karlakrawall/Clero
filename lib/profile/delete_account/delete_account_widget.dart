import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_form_page.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'delete_account_model.dart';
export 'delete_account_model.dart';

class DeleteAccountWidget extends StatefulWidget {
  const DeleteAccountWidget({super.key});

  static String routeName = 'DeleteAccount';
  static String routePath = '/DeleteAccount';

  @override
  State<DeleteAccountWidget> createState() => _DeleteAccountWidgetState();
}

class _DeleteAccountWidgetState extends State<DeleteAccountWidget> {
  late DeleteAccountModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DeleteAccountModel());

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
      title: 'We\'re sorry to see you go! ',
      isCentered: true,
      onBack: () => context.goWithoutAnimation(ProfileWidget.routeName),
      children: [
        Text.rich(
          TextSpan(
            text:
                'Deleting your account will permanently remove all your data, including your profile, settings, and saved information. This action ',
            children: [
              TextSpan(text: 'cannot be undone.', style: CleroText.bodyBold),
              TextSpan(
                text:
                    '\n\nIf you’re sure you want to proceed, please confirm below.',
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: CleroText.body,
        ),
        const SizedBox(height: 40.0),
        CleroButton.danger(
          text: 'Delete Account',
          onPressed: () async {
            await authManager.deleteUser(context);
            GoRouter.of(context).prepareAuthEvent();
            await authManager.signOut();
            GoRouter.of(context).clearRedirectLocation();

            context.goNamedAuth(
              LoginWidget.routeName,
              context.mounted,
              extra: withoutAnimation,
            );
          },
        ),
      ],
    );
  }
}
