import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Whether the app has the room of a tablet. Phones stay below this in both
/// orientations, and so does a narrow window beside another app.
bool isTabletSize(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.shortestSide >= 600.0 && size.width >= 720.0;
}

/// Whether a tablet of [from] or wider shows two columns. Large system text
/// needs more room.
bool hasRoomForColumns(BuildContext context, {double from = 720.0}) =>
    isTabletSize(context) &&
    MediaQuery.sizeOf(context).width >=
        from * math.max(1.0, MediaQuery.textScalerOf(context).scale(16.0) / 16);

/// The [first] and [second] group of a page: below each other, or beside each
/// other if [isSideBySide].
///
/// Turning the tablet or resizing the window can change [isSideBySide]. What
/// is entered in the groups is kept.
class CleroColumns extends StatefulWidget {
  const CleroColumns({
    super.key,
    required this.isSideBySide,
    required this.first,
    required this.second,
    required this.gap,
    this.firstFlex = 1,
    this.secondFlex = 1,
  });

  final bool isSideBySide;
  final List<Widget> first;
  final List<Widget> second;

  /// The space between the widgets of a group.
  final double gap;

  /// How the width is shared when side by side.
  final int firstFlex;
  final int secondFlex;

  @override
  State<CleroColumns> createState() => _CleroColumnsState();
}

class _CleroColumnsState extends State<CleroColumns> {
  final _firstKey = GlobalKey();
  final _secondKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final first = _group(_firstKey, widget.first);
    final second = _group(_secondKey, widget.second);
    if (widget.isSideBySide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: widget.firstFlex, child: first),
          const SizedBox(width: 20.0),
          Expanded(flex: widget.secondFlex, child: second),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        first,
        if (widget.first.isNotEmpty && widget.second.isNotEmpty)
          SizedBox(height: widget.gap),
        second,
      ],
    );
  }

  Widget _group(Key key, List<Widget> children) => Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) SizedBox(height: widget.gap),
            child,
          ],
        ],
      );
}
