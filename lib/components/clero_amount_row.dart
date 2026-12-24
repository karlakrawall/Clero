import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A row in a card with an amount, such as "4500 CHF".
class CleroAmountRow extends StatelessWidget {
  const CleroAmountRow({
    super.key,
    required this.title,
    required this.amount,
    required this.unit,
  });

  final String title;
  final String amount;
  final String unit;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Expanded(child: Text(title, style: CleroText.body)),
              const SizedBox(width: 8.0),
              Text(amount, style: CleroText.bodyBold),
              const SizedBox(width: 4.0),
              Text(
                unit,
                style: CleroText.body.copyWith(color: CleroColors.slate),
              ),
            ],
          ),
        ),
      );
}
