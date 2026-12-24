import '/components/clero_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A row in a card with an amount, such as "4500 CHF", that can be edited.
class CleroAmountRow extends StatelessWidget {
  const CleroAmountRow({
    super.key,
    required this.title,
    required this.amount,
    required this.unit,
    this.onEdit,
  });

  final String title;
  final String amount;
  final String unit;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64.0),
        child: Padding(
          padding:
              EdgeInsets.fromLTRB(16.0, 8.0, onEdit == null ? 16.0 : 6.0, 8.0),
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
              if (onEdit != null)
                CleroIconButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit $title',
                  color: CleroColors.violet,
                  onPressed: onEdit,
                ),
            ],
          ),
        ),
      );
}
