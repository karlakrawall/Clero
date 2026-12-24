import '/components/clero_button.dart';
import '/components/clero_columns.dart';
import '/components/clero_navigation.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'welcome_model.dart';
export 'welcome_model.dart';

class WelcomeWidget extends StatefulWidget {
  const WelcomeWidget({super.key});

  static String routeName = 'welcome';
  static String routePath = '/welcome';

  @override
  State<WelcomeWidget> createState() => _WelcomeWidgetState();
}

class _WelcomeWidgetState extends State<WelcomeWidget> {
  late WelcomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => WelcomeModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: CleroColors.nightViolet,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: MediaQuery.sizeOf(context).height * 0.82,
              left: -width * 0.25,
              child: Container(
                width: width * 1.5,
                height: width * 1.5,
                decoration: const BoxDecoration(
                  color: CleroColors.violetLine,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    // Near the middle of a tablet.
                    constraints: BoxConstraints(
                        minHeight: isTabletSize(context)
                            ? constraints.maxHeight
                            : 0.0),
                    alignment: const Alignment(0.0, -0.4),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500.0),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/Group_16.png',
                            height: 200.0,
                            fit: BoxFit.fitHeight,
                          ),
                          const SizedBox(height: 24.0),
                          Text(
                            'Clero',
                            style: CleroText.pageTitle.copyWith(
                              color: Colors.white,
                              fontSize: 48.0,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              'Know your recency and deadlines, and stay on track. ',
                              textAlign: TextAlign.center,
                              style: CleroText.body
                                  .copyWith(color: CleroColors.lilacText),
                            ),
                          ),
                          const SizedBox(height: 48.0),
                          CleroButton.white(
                            text: 'Create Account',
                            onPressed: () async => context.goWithoutAnimation(
                                CreateAccount1Widget.routeName),
                          ),
                          const SizedBox(height: 12.0),
                          CleroButton.outlined(
                            text: 'Login',
                            onPressed: () async => context
                                .goWithoutAnimation(LoginWidget.routeName),
                          ),
                          const SizedBox(height: 24.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
