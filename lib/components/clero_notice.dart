import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A tinted note, with an [icon] if given. It can open something with [onTap].
class CleroNotice extends StatelessWidget {
  const CleroNotice({super.key, this.icon, required this.text, this.onTap});

  final IconData? icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: CleroColors.noticeTint,
        borderRadius: BorderRadius.circular(16.0),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56.0),
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 24.0, color: CleroColors.violet),
                  const SizedBox(width: 10.0),
                ],
                Flexible(child: Text(text, style: CleroText.bodySemiBold)),
              ],
            ),
          ),
        ),
      );
}
