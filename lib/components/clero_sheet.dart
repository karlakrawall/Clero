import '/components/clero_button.dart';
import '/components/clero_columns.dart';
import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// Opens [sheet] from the bottom, or in the middle of a tablet. It is as high
/// as its content, up to 90% of the screen above the keyboard. Tapping outside
/// closes it, and so does swiping down from the bottom.
Future<void> showCleroSheet(BuildContext context, Widget sheet) {
  Widget build(BuildContext context) {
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
  }

  if (isTabletSize(context)) {
    return showDialog(
      context: context,
      useRootNavigator: false,
      builder: (context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560.0),
          child: build(context),
        ),
      ),
    );
  }
  return showModalBottomSheet(
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    context: context,
    builder: build,
  );
}

/// Tells the [CleroSheet] around a field that the user changed the field. Text
/// fields don't need it.
class SheetEntryChanged extends Notification {
  const SheetEntryChanged();
}

/// The frame of a sheet that [showCleroSheet] opens. It has a [closeText]
/// button beside the main [button], or a cross at the top if [hasCross].
///
/// Once something is entered, closing the sheet asks before it is lost. A
/// [button] that saves closes the sheet with [Navigator.pop], which never asks.
class CleroSheet extends StatefulWidget {
  const CleroSheet({
    super.key,
    required this.icon,
    this.title,
    this.hasCross = false,
    this.button,
    String? closeText,
    this.hasEqualButtons = false,
    required this.children,
  }) : closeText = closeText ?? (button == null ? 'Close' : 'Cancel');

  final IconData icon;
  final String? title;
  final bool hasCross;
  final Widget? button;

  /// "Cancel" if the [button] saves an entry, and "Close" without a [button].
  final String closeText;

  /// Gives a long [closeText] as much room as the [button], which is otherwise
  /// twice as wide.
  final bool hasEqualButtons;

  /// The content below the [title], with a gap of 16 in between.
  final List<Widget> children;

  @override
  State<CleroSheet> createState() => _CleroSheetState();
}

class _CleroSheetState extends State<CleroSheet> {
  bool _hasEntry = false;

  void _onEntryChanged() {
    if (!_hasEntry) {
      setState(() => _hasEntry = true);
    }
  }

  /// Whether it is in the middle of a tablet, and not at the bottom.
  bool get _isCentered => ModalRoute.of(context) is DialogRoute;

  Future<void> _close() => Navigator.maybePop(context);

  Future<void> _confirmClosing() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CleroColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Discard your changes?', style: CleroText.sectionTitle),
        content: Text(
          'What you entered has not been saved yet.',
          style: CleroText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Discard',
              style: CleroText.bodyBold.copyWith(color: CleroColors.danger),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Keep editing',
              style: CleroText.bodyBold.copyWith(color: CleroColors.violet),
            ),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_hasEntry,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _confirmClosing();
          }
        },
        child: NotificationListener<SheetEntryChanged>(
          onNotification: (_) {
            _onEntryChanged();
            return true;
          },
          child: GestureDetector(
            // Swiping down closes the sheet without asking the PopScope, so
            // take over the swipe while there is something to lose.
            onVerticalDragEnd: _hasEntry && !_isCentered
                ? (details) {
                    if ((details.primaryVelocity ?? 0.0) > 0.0) {
                      _close();
                    }
                  }
                : null,
            child: Material(
              color: CleroColors.background,
              borderRadius: _isCentered
                  ? BorderRadius.circular(24.0)
                  : const BorderRadius.vertical(top: Radius.circular(24.0)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(),
                  Flexible(child: _content()),
                ],
              ),
            ),
          ),
        ),
      );

  // Above the scrolling content, so that it can always be swiped down.
  Widget _header() => SizedBox(
        width: double.infinity,
        height: widget.hasCross ? 60.0 : 28.0,
        child: Stack(
          children: [
            if (!_isCentered)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  margin: const EdgeInsets.only(top: 10.0),
                  decoration: BoxDecoration(
                    color: CleroColors.airportBorder,
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                ),
              ),
            if (widget.hasCross)
              PositionedDirectional(
                top: 12.0,
                end: 12.0,
                child: CleroIconButton(
                  icon: Icons.close_rounded,
                  label: 'Close',
                  onPressed: _close,
                ),
              ),
          ],
        ),
      );

  Widget _content() => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16.0,
          0.0,
          16.0,
          _isCentered ? 24.0 : 16.0 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500.0),
            child: Form(
              onChanged: _onEntryChanged,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(widget.icon, size: 32.0, color: CleroColors.violet),
                  if (widget.title != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        widget.title!,
                        textAlign: TextAlign.center,
                        style: CleroText.sheetTitle,
                      ),
                    ),
                  for (final child in widget.children) ...[
                    const SizedBox(height: 16.0),
                    child,
                  ],
                  const SizedBox(height: 24.0),
                  _buttons(),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buttons() {
    final button = widget.button;
    if (widget.hasCross) {
      return button ?? const SizedBox.shrink();
    }
    final close = CleroButton.soft(
      text: widget.closeText,
      onPressed: _close,
      showSpinner: false,
    );
    if (button == null) {
      return close;
    }
    // Side by side, unless large text leaves no room.
    return MediaQuery.textScalerOf(context).scale(16.0) > 20.0
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [button, const SizedBox(height: 12.0), close],
          )
        : Row(
            children: [
              Expanded(child: close),
              const SizedBox(width: 12.0),
              Expanded(flex: widget.hasEqualButtons ? 1 : 2, child: button),
            ],
          );
  }
}
