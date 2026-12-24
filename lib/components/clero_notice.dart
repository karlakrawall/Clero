import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A tinted note with an icon.
class CleroNotice extends StatelessWidget {
  const CleroNotice({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: CleroColors.noticeTint,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24.0, color: CleroColors.violet),
            const SizedBox(width: 10.0),
            Flexible(
              child: Text(
                text,
                style: CleroText.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}
