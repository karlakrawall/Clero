import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'package:flutter/material.dart';

/// The main button of a page. It shows a spinner until [onPressed] is done,
/// unless [showSpinner] is false. Without [onPressed] it is grey.
class CleroButton extends StatelessWidget {
  const CleroButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.showSpinner = true,
    this.icon,
  })  : color = CleroColors.violet,
        textColor = Colors.white,
        borderColor = Colors.transparent;

  /// For violet cards and pages.
  const CleroButton.white({
    super.key,
    required this.text,
    required this.onPressed,
    this.showSpinner = true,
  })  : icon = null,
        color = Colors.white,
        textColor = CleroColors.violet,
        borderColor = Colors.transparent;

  /// The second button beside a main one.
  const CleroButton.soft({
    super.key,
    required this.text,
    required this.onPressed,
    this.showSpinner = true,
  })  : icon = null,
        color = CleroColors.noticeTint,
        textColor = CleroColors.violet,
        borderColor = Colors.transparent;

  /// The second button on a violet page.
  const CleroButton.outlined({
    super.key,
    required this.text,
    required this.onPressed,
    this.showSpinner = true,
  })  : icon = null,
        color = Colors.transparent,
        textColor = Colors.white,
        borderColor = Colors.white;

  /// For a step that can't be undone.
  const CleroButton.danger({
    super.key,
    required this.text,
    required this.onPressed,
    this.showSpinner = true,
  })  : icon = null,
        color = Colors.white,
        textColor = CleroColors.danger,
        borderColor = CleroColors.danger;

  final String text;
  final Future<void> Function()? onPressed;
  final bool showSpinner;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => FFButtonWidget(
        text: text,
        onPressed: onPressed,
        showLoadingIndicator: showSpinner,
        icon: icon == null ? null : Icon(icon, size: 24.0, color: textColor),
        options: FFButtonOptions(
          width: double.infinity,
          height: 54.0,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          color: color,
          disabledColor: CleroColors.line,
          disabledTextColor: CleroColors.slate,
          textStyle: CleroText.button.copyWith(color: textColor),
          elevation: 0.0,
          borderSide: BorderSide(color: borderColor, width: 1.5),
          borderRadius: BorderRadius.circular(16.0),
        ),
      );
}
