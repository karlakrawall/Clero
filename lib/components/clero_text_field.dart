import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A white text field with an optional [label] above and [error] below.
class CleroTextField extends StatelessWidget {
  const CleroTextField({
    super.key,
    this.label,
    required this.controller,
    required this.focusNode,
    this.hint,
    this.error,
    this.onChanged,
    this.autofillHints,
    this.keyboardType,
    this.isHidden,
    this.onToggleHidden,
    this.autofocus = false,
    this.maxLength,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.onEditingComplete,
  });

  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? error;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;

  /// For passwords: whether the text is hidden. An eye button calls
  /// [onToggleHidden].
  final bool? isHidden;
  final VoidCallback? onToggleHidden;
  final bool autofocus;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final VoidCallback? onEditingComplete;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 8.0),
              child: Text(label!, style: CleroText.bodySemiBold),
            ),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            autofillHints: autofillHints,
            keyboardType: keyboardType,
            obscureText: isHidden ?? false,
            autofocus: autofocus,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            textAlign: textAlign,
            onEditingComplete: onEditingComplete,
            style: CleroText.body,
            cursorColor: CleroColors.violet,
            decoration: InputDecoration(
              hintText: hint,
              counterText: '',
              hintStyle: CleroText.body.copyWith(color: CleroColors.slate),
              filled: true,
              fillColor: CleroColors.surface,
              contentPadding: const EdgeInsets.all(16.0),
              enabledBorder: _border(
                error == null ? CleroColors.airportBorder : CleroColors.danger,
              ),
              focusedBorder: _border(CleroColors.violet),
              suffixIcon: isHidden == null
                  ? null
                  : InkWell(
                      onTap: onToggleHidden,
                      focusNode: FocusNode(skipTraversal: true),
                      child: Icon(
                        isHidden!
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 24.0,
                        color: CleroColors.slate,
                      ),
                    ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4.0, 6.0, 4.0, 0.0),
              child: Text(
                error!,
                style: CleroText.caption.copyWith(color: CleroColors.danger),
              ),
            ),
        ],
      );

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(14.0),
      );
}
