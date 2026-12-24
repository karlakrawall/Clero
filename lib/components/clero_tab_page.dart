import '/components/clero_nav_bar.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of the four main pages: the "Clero" header, the scrolling
/// [sections] and the navigation bar.
class CleroTabPage extends StatelessWidget {
  const CleroTabPage({
    super.key,
    this.scaffoldKey,
    required this.tab,
    required this.sections,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final CleroTab tab;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            key: scaffoldKey,
            backgroundColor: CleroColors.background,
            body: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Header(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          16.0,
                          4.0,
                          16.0,
                          CleroNavBar.height +
                              CleroNavBar.bottomMargin(context) +
                              20.0,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 500.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (index, section)
                                    in sections.indexed) ...[
                                  if (index > 0) const SizedBox(height: 20.0),
                                  section,
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                CleroNavBar(current: tab),
              ],
            ),
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48.0),
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          alignment: AlignmentDirectional.centerStart,
          child: Text('Clero', style: CleroText.wordmark),
        ),
      );
}
