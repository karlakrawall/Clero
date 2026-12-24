import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A line of text that opens another page. Only [link] is in violet.
class CleroTextLink extends StatelessWidget {
  const CleroTextLink({
    super.key,
    this.text = '',
    this.link = '',
    this.textAfter = '',
    required this.onTap,
  });

  final String text;
  final String link;
  final String textAfter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          minimumSize: const Size(44.0, 44.0),
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
        ),
        child: Text.rich(
          TextSpan(
            text: text,
            children: [
              TextSpan(
                text: link,
                style: CleroText.bodyBold.copyWith(color: CleroColors.violet),
              ),
              TextSpan(text: textAfter),
            ],
          ),
          textAlign: TextAlign.center,
          style: CleroText.body,
        ),
      );
}
