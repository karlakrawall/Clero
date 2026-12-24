import '/components/clero_nav_bar.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'dart:math' as math;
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
    this.button,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final CleroTab tab;
  final List<Widget> sections;

  /// The main button. It sits above the navigation bar, or below the
  /// [sections] when they fill the page.
  final Widget? button;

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
                      child: LayoutBuilder(builder: _scrollView),
                    ),
                  ],
                ),
                // Would cover the field above the keyboard.
                if (MediaQuery.viewInsetsOf(context).bottom == 0.0)
                  CleroNavBar(current: tab),
              ],
            ),
          ),
        ),
      );

  Widget _scrollView(BuildContext context, BoxConstraints constraints) {
    final padding = EdgeInsets.fromLTRB(
      16.0,
      4.0,
      16.0,
      CleroNavBar.height + CleroNavBar.bottomMargin(context) + 20.0,
    );
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 500.0,
            minHeight: math.max(0.0, constraints.maxHeight - padding.vertical),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, section) in sections.indexed) ...[
                    if (index > 0) const SizedBox(height: 20.0),
                    section,
                  ],
                ],
              ),
              if (button != null)
                Padding(
                  padding: const EdgeInsets.only(top: 32.0),
                  child: button,
                ),
            ],
          ),
        ),
      ),
    );
  }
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
