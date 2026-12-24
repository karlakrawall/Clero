import '/components/clero_columns.dart';
import '/components/clero_nav_bar.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of the four main pages: the "Clero" header, the scrolling
/// [sections] and the navigation bar. On a tablet, the [sideSections] are
/// beside the [sections].
class CleroTabPage extends StatelessWidget {
  const CleroTabPage({
    super.key,
    this.scaffoldKey,
    required this.tab,
    required this.sections,
    this.sideSections = const [],
    this.sideBySideFrom = 720.0,
    this.isSideWider = false,
    this.button,
    this.isButtonBelowSide = false,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final CleroTab tab;
  final List<Widget> sections;

  /// Come after the [sections] on a phone.
  final List<Widget> sideSections;

  /// The width that a tablet needs to show the [sideSections] at the side.
  final double sideBySideFrom;
  final bool isSideWider;

  /// The main button. It sits above the navigation bar, or below the
  /// [sections] when they fill the page.
  final Widget? button;

  /// Whether the [button] is below the [sideSections] when they are at the
  /// side, and not below the [sections].
  final bool isButtonBelowSide;

  bool _isSideBySide(BuildContext context) =>
      sideSections.isNotEmpty &&
      hasRoomForColumns(context, from: sideBySideFrom);

  double _maxWidth(BuildContext context) => _isSideBySide(context)
      ? 1100.0
      : isTabletSize(context)
          ? 680.0
          : 500.0;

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
                    // On a tablet, the header lines up with the sections.
                    _Header(
                      maxWidth:
                          isTabletSize(context) ? _maxWidth(context) : null,
                    ),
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
    final side = isTabletSize(context) ? 24.0 : 16.0;
    final isSideBySide = _isSideBySide(context);
    final below = button == null
        ? null
        : Padding(padding: const EdgeInsets.only(top: 32.0), child: button);
    final padding = EdgeInsets.fromLTRB(
      side,
      4.0,
      side,
      CleroNavBar.height + CleroNavBar.bottomMargin(context) + 20.0,
    );
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _maxWidth(context),
            minHeight: math.max(0.0, constraints.maxHeight - padding.vertical),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleroColumns(
                isSideBySide: isSideBySide,
                gap: 20.0,
                firstFlex: isSideWider ? 2 : 1,
                secondFlex: isSideWider ? 3 : 1,
                first: [
                  ...sections,
                  if (below != null && isSideBySide && !isButtonBelowSide)
                    below,
                ],
                second: [
                  ...sideSections,
                  if (below != null && isSideBySide && isButtonBelowSide) below,
                ],
              ),
              if (below != null && !isSideBySide) below,
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.maxWidth});

  final double? maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1.0,
          child: Container(
            constraints: BoxConstraints(
              minHeight: 48.0,
              // With the space at the sides.
              maxWidth: maxWidth == null ? double.infinity : maxWidth! + 48.0,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: maxWidth == null ? 20.0 : 28.0,
            ),
            alignment: AlignmentDirectional.centerStart,
            child: Text('Clero', style: CleroText.wordmark),
          ),
        ),
      );
}
