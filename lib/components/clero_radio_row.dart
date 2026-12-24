import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A row in a card with a radio button. The label is bold when selected.
class CleroRadioRow extends StatelessWidget {
  const CleroRadioRow({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isSelected,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60.0),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Container(
                  width: 24.0,
                  height: 24.0,
                  decoration: BoxDecoration(
                    color: CleroColors.surface,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: CleroColors.violet, width: 7.0)
                        : Border.all(color: CleroColors.switchOff, width: 1.5),
                  ),
                ),
                const SizedBox(width: 14.0),
                Expanded(
                  child: Text(
                    title,
                    style: isSelected ? CleroText.bodyBold : CleroText.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
