import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// The line icons of the app, stored as `assets/images/icon_<name>.png`.
enum CleroIcons {
  add,
  blockHours('block_hours'),
  calendar,
  check,
  close,
  deadlines,
  delete,
  earnings,
  edit,
  flights,
  hint,
  home,
  info,
  plane,
  profile,
  rgc,
  sickDays('sick_days');

  const CleroIcons([this._fileName]);

  final String? _fileName;

  String get asset => 'assets/images/icon_${_fileName ?? name}.png';
}

class CleroIcon extends StatelessWidget {
  const CleroIcon(
    this.icon, {
    super.key,
    this.size = 24.0,
    this.color = CleroColors.violet,
  });

  final CleroIcons icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Image.asset(
        icon.asset,
        width: size,
        height: size,
        color: color,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
}

/// An icon that can be tapped: at least 44 x 44, on a [fill] tile if given.
class CleroIconButton extends StatelessWidget {
  const CleroIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = CleroColors.slate,
    this.fill,
    this.iconSize = 22.0,
    this.radius = 14.0,
  });

  final CleroIcons icon;

  /// What the button does, read out by screen readers.
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color? fill;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: fill ?? Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44.0,
              height: 44.0,
              child: Center(
                child: CleroIcon(icon, size: iconSize, color: color),
              ),
            ),
          ),
        ),
      );
}
