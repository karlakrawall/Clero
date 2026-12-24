import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The frame of the account pages, such as login: an optional back button, a
/// large title, an optional [help] text and the scrolling [children].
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
                Padding(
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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      16.0,
                      24.0,
                      16.0,
                      24.0 + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Center(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
