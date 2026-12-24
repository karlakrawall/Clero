import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A white text field with its [label] above and an optional [error] below.
class CleroTextField extends StatelessWidget {
  const CleroTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.focusNode,
    this.hint,
    this.error,
    this.onChanged,
    this.autofillHints,
    this.keyboardType,
    this.isHidden,
    this.onToggleHidden,
  });

  final String label;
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

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 8.0),
            child: Text(label, style: CleroText.bodySemiBold),
          ),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            autofillHints: autofillHints,
            keyboardType: keyboardType,
            obscureText: isHidden ?? false,
            style: CleroText.body,
            cursorColor: CleroColors.violet,
            decoration: InputDecoration(
              hintText: hint,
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
