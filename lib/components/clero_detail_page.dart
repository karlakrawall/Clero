import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of a page without the navigation bar: a back button, a centred
/// title and the scrolling [children].
class CleroDetailPage extends StatelessWidget {
  const CleroDetailPage({
    super.key,
    this.scaffoldKey,
    required this.title,
    required this.onBack,
    this.action,
    required this.children,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final String title;
  final VoidCallback onBack;

  /// A button of 44 x 44 on the right of the title.
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GestureDetector(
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 0.0),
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
                        16.0,
                        20.0,
                        16.0,
                        20.0 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (index, child)
                                  in children.indexed) ...[
                                if (index > 0) const SizedBox(height: 16.0),
                                child,
                              ],
                            ],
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
