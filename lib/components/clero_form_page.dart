import '/components/clero_columns.dart';
import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of the account pages, such as login: an optional back button, a
/// large title, an optional [help] text and the scrolling [children]. On a
/// tablet, short pages are near the middle of the screen.
class CleroFormPage extends StatelessWidget {
  const CleroFormPage({
    super.key,
    this.scaffoldKey,
    required this.title,
    this.help,
    this.step,
    this.onBack,
    this.isCentered = false,
    required this.children,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;
  final String title;
  final String? help;

  /// A short text on the right of the back button, such as "step 1/2".
  final String? step;
  final VoidCallback? onBack;

  /// Whether the [title] and [help] are centred.
  final bool isCentered;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isTablet = isTabletSize(context);
    final textAlign = isCentered ? TextAlign.center : TextAlign.start;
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
                    maxWidth: isTablet ? 532.0 : double.infinity,
                  ),
                  padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 0.0),
                  child: SizedBox(
                    height: 44.0,
                    child: Row(
                      children: [
                        if (onBack != null)
                          CleroIconButton(
                            icon: Icons.arrow_back,
                            label: 'Back',
                            color: CleroColors.ink,
                            fill: CleroColors.surface,
                            onPressed: onBack,
                          ),
                        const Spacer(),
                        if (step != null)
                          Text(
                            step!,
                            style: CleroText.body
                                .copyWith(color: CleroColors.slate),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        16.0,
                        24.0,
                        16.0,
                        24.0 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      child: Container(
                        constraints: BoxConstraints(
                            minHeight: isTablet
                                ? math.max(
                                    0.0,
                                    constraints.maxHeight -
                                        48.0 -
                                        MediaQuery.viewPaddingOf(context)
                                            .bottom)
                                : 0.0),
                        alignment: const Alignment(0.0, -0.4),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                title,
                                textAlign: textAlign,
                                style: CleroText.pageTitle,
                              ),
                              if (help != null) ...[
                                const SizedBox(height: 8.0),
                                Text(
                                  help!,
                                  textAlign: textAlign,
                                  style: CleroText.help,
                                ),
                              ],
                              const SizedBox(height: 24.0),
                              ...children,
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
        ),
      ),
    );
  }
}
