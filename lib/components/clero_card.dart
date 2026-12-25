import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A title on the page background, with its content below. [action] is a
/// button on the right of the title.
class CleroSection extends StatelessWidget {
  const CleroSection({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            // Room to tap the action.
            constraints:
                BoxConstraints(minHeight: action == null ? 36.0 : 44.0),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4.0),
                    child: Text(title, style: CleroText.sectionTitle),
                  ),
                ),
                if (action != null) action!,
              ],
            ),
          ),
          child,
        ],
      );
}

/// A white card, or a violet one with [CleroCard.violet]. The rows inside are
/// separated by a thin line.
class CleroCard extends StatelessWidget {
  const CleroCard({super.key, required this.rows})
      : color = CleroColors.surface,
        lineColor = CleroColors.line,
        radius = 16.0;

  const CleroCard.violet({super.key, required this.rows})
      : color = CleroColors.nightViolet,
        lineColor = CleroColors.violetLine,
        radius = 20.0;

  final List<Widget> rows;
  final Color color;
  final Color lineColor;
  final double radius;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0)
                Container(
                  height: 1.0,
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  color: lineColor,
                ),
              row,
            ],
          ],
        ),
      );
}

/// A row in a card with a name, and an [icon] if given, on the left and its
/// value on the right.
class CleroDetailRow extends StatelessWidget {
  const CleroDetailRow(
    this.name,
    this.value, {
    super.key,
    this.icon,
    this.onViolet = false,
    this.isTotal = false,
  });

  final IconData? icon;
  final bool onViolet;

  /// Whether the row sums up the rows above.
  final bool isTotal;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textColor = onViolet ? Colors.white : CleroColors.ink;
    return Container(
      constraints: const BoxConstraints(minHeight: 56.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 24.0, color: CleroColors.violet),
            const SizedBox(width: 12.0),
          ],
          // The value moves below the name when large text leaves no room.
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12.0,
              children: [
                Text(
                  name,
                  style: isTotal
                      ? CleroText.bodyBold.copyWith(color: textColor)
                      : CleroText.body.copyWith(
                          color: onViolet
                              ? CleroColors.lilacText
                              : CleroColors.slate,
                        ),
                ),
                Text(
                  value,
                  style: (isTotal ? CleroText.rowTitle : CleroText.bodyBold)
                      .copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A tinted box with a name on the left and an important value on the right.
class CleroHighlight extends StatelessWidget {
  const CleroHighlight({super.key, required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: CleroColors.noticeTint,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Row(
          children: [
            Expanded(child: Text(name, style: CleroText.body)),
            const SizedBox(width: 12.0),
            Text(
              value,
              style: CleroText.bodyBold.copyWith(color: CleroColors.violet),
            ),
          ],
        ),
      );
}
