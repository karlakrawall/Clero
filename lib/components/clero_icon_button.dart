import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// An icon that can be tapped: at least 44 x 44, on a [fill] tile if given.
class CleroIconButton extends StatelessWidget {
  const CleroIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = CleroColors.slate,
    this.fill,
  });

  final IconData icon;

  /// What the button does, read out by screen readers.
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color? fill;

  @override
  Widget build(BuildContext context) => Semantics(
        // Keeps the label apart from a title beside the button.
        container: true,
        button: true,
        label: label,
        child: Material(
          color: fill ?? Colors.transparent,
          borderRadius: BorderRadius.circular(14.0),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44.0,
              height: 44.0,
              child: Icon(icon, size: 24.0, color: color),
            ),
          ),
        ),
      );
}
