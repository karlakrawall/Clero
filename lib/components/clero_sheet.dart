import '/components/clero_columns.dart';
import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// Opens [sheet] from the bottom. It is as high as its content, up to 90% of
/// the screen above the keyboard, and not wider than needed on a tablet.
Future<void> showCleroSheet(BuildContext context, Widget sheet) =>
    showModalBottomSheet(
      isScrollControlled: true,
      constraints:
          isTabletSize(context) ? const BoxConstraints(maxWidth: 560.0) : null,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      context: context,
      builder: (context) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: (MediaQuery.sizeOf(context).height - keyboard) * 0.9,
              ),
              child: sheet,
            ),
          ),
        );
      },
    );

/// The frame of a sheet that [showCleroSheet] opens. It can be left with a
/// "Leave" button below the [button], or with a cross at the top if [hasCross].
class CleroSheet extends StatelessWidget {
  const CleroSheet({
    super.key,
    required this.icon,
    this.title,
    this.hasCross = false,
    this.button,
    required this.children,
  });

  final IconData icon;
  final String? title;
  final bool hasCross;
  final Widget? button;

  /// The content below the [title], with a gap of 16 in between.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
        color: CleroColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.0,
            hasCross ? 12.0 : 28.0,
            16.0,
            16.0 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasCross)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: CleroIconButton(
                        icon: Icons.close_rounded,
                        label: 'Close',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  Icon(icon, size: 32.0, color: CleroColors.violet),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        title!,
                        textAlign: TextAlign.center,
                        style: CleroText.sheetTitle,
                      ),
                    ),
                  for (final child in children) ...[
                    const SizedBox(height: 16.0),
                    child,
                  ],
                  const SizedBox(height: 24.0),
                  if (button != null) button!,
                  if (!hasCross)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(88.0, 44.0),
                          ),
                          child: Text(
                            'Leave',
                            style: CleroText.bodySemiBold
                                .copyWith(color: CleroColors.slate),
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
