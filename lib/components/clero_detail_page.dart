import '/components/clero_columns.dart';
import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of a page without the navigation bar: a back button, a centred
/// title and the scrolling [children]. On a tablet, the [sideChildren] are
/// beside the [children].
class CleroDetailPage extends StatelessWidget {
  const CleroDetailPage({
    super.key,
    this.scaffoldKey,
    required this.title,
    required this.onBack,
    this.action,
    required this.children,
    this.sideChildren = const [],
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final String title;
  final VoidCallback onBack;

  /// A button of 44 x 44 on the right of the title.
  final Widget? action;
  final List<Widget> children;

  /// Come after the [children] on a phone.
  final List<Widget> sideChildren;

  @override
  Widget build(BuildContext context) {
    final isTablet = isTabletSize(context);
    final isSideBySide = sideChildren.isNotEmpty && hasRoomForColumns(context);
    final maxWidth = isSideBySide ? 1100.0 : 500.0;
    final side = isTablet ? 24.0 : 16.0;
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: CleroColors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  // On a tablet, the buttons line up with the children.
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? maxWidth + 2 * side : double.infinity,
                  ),
                  padding: EdgeInsets.fromLTRB(side, 4.0, side, 0.0),
                  child: Row(
                    children: [
                      CleroIconButton(
                        icon: Icons.arrow_back,
                        label: 'Back',
                        color: CleroColors.ink,
                        fill: CleroColors.surface,
                        onPressed: onBack,
                      ),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: CleroText.cardTitle,
                        ),
                      ),
                      action ?? const SizedBox(width: 44.0),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      20.0,
                      side,
                      20.0 + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: CleroColumns(
                          isSideBySide: isSideBySide,
                          gap: 16.0,
                          first: children,
                          second: sideChildren,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
