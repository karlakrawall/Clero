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
    this.headerAction,
    this.sideDrawer,
    this.top,
    required this.sections,
    this.sideSections = const [],
    this.sideBySideFrom = 720.0,
    this.isSideWider = false,
    this.button,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final CleroTab tab;

  /// A button of 44 x 44 on the right of the "Clero" title.
  final Widget? headerAction;

  /// A drawer that slides in from the right, for example by [headerAction].
  final Widget? sideDrawer;

  /// Above the [sections] and [sideSections], over the whole width.
  final Widget? top;
  final List<Widget> sections;

  /// Come after the [sections] on a phone.
  final List<Widget> sideSections;

  /// The width that a tablet needs to show the [sideSections] at the side.
  final double sideBySideFrom;
  final bool isSideWider;

  /// The main button. It sits above the navigation bar, or below the
  /// [sections] when they fill the page. With two columns, it is below both, so
  /// that people see that it comes after them, and always in view.
  final Widget? button;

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
            endDrawer: sideDrawer,
            body: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // On a tablet, the header lines up with the sections.
                    _Header(
                      action: headerAction,
                      maxWidth:
                          isTabletSize(context) ? _maxWidth(context) : null,
                    ),
                    Flexible(child: LayoutBuilder(builder: _scrollView)),
                    if (_isButtonFixed(context)) _fixedButton(context),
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

  bool _isButtonFixed(BuildContext context) =>
      button != null && _isSideBySide(context);

  /// The space that the navigation bar covers.
  double _navBarSpace(BuildContext context) =>
      CleroNavBar.height + CleroNavBar.bottomMargin(context) + 20.0;

  Widget _fixedButton(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24.0,
          20.0,
          24.0,
          // The keyboard hides the navigation bar.
          MediaQuery.viewInsetsOf(context).bottom == 0.0
              ? _navBarSpace(context)
              : 20.0,
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500.0),
            child: button,
          ),
        ),
      );

  Widget _scrollView(BuildContext context, BoxConstraints constraints) {
    final side = isTabletSize(context) ? 24.0 : 16.0;
    final isButtonFixed = _isButtonFixed(context);
    final padding = EdgeInsets.fromLTRB(
      side,
      4.0,
      side,
      isButtonFixed ? 0.0 : _navBarSpace(context),
    );
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _maxWidth(context),
            minHeight: isButtonFixed
                ? 0.0
                : math.max(0.0, constraints.maxHeight - padding.vertical),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (top != null) ...[top!, const SizedBox(height: 16.0)],
                  CleroColumns(
                    isSideBySide: _isSideBySide(context),
                    gap: 16.0,
                    firstFlex: isSideWider ? 2 : 1,
                    secondFlex: isSideWider ? 3 : 1,
                    first: sections,
                    second: sideSections,
                  ),
                ],
              ),
              if (button != null && !isButtonFixed)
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
  const _Header({this.maxWidth, this.action});

  final double? maxWidth;
  final Widget? action;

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
            // The icon of the action lines up with the edge of the sections.
            padding: EdgeInsetsDirectional.only(
              start: maxWidth == null ? 20.0 : 28.0,
              end: maxWidth == null ? 8.0 : 16.0,
            ),
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              children: [
                Expanded(child: Text('Clero', style: CleroText.wordmark)),
                if (action != null) action!,
              ],
            ),
          ),
        ),
      );
}
