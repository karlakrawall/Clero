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
            constraints: const BoxConstraints(minHeight: 44.0),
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

/// A row in a card with a name on the left and its value on the right.
class CleroDetailRow extends StatelessWidget {
  const CleroDetailRow(this.name, this.value, {super.key});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            Text(
              name,
              style: CleroText.body.copyWith(color: CleroColors.slate),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: CleroText.bodyBold,
              ),
            ),
          ],
        ),
      );
}
