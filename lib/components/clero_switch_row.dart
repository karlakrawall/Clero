import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A row in a card that is switched on or off. It can't be changed while
/// [onChanged] is null.
class CleroSwitchRow extends StatelessWidget {
  const CleroSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 58.0),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: CleroText.bodySemiBold,
                ),
              ),
              const SizedBox(width: 12.0),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeColor: CleroColors.violet,
                activeTrackColor: CleroColors.violet,
                inactiveTrackColor: CleroColors.switchOff,
                inactiveThumbColor: Colors.white,
              ),
            ],
          ),
        ),
      );
}
