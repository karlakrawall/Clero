import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A row in a card that is switched on or off. It can't be changed while
/// [onChanged] is null.
class CleroSwitchRow extends StatelessWidget {
  const CleroSwitchRow({
    super.key,
    required this.title,
    this.caption,
    required this.value,
    required this.onChanged,
  });

  final String title;

  /// A smaller line below the [title].
  final String? caption;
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: CleroText.bodySemiBold),
                    if (caption != null)
                      Text(caption!, style: CleroText.smallCaption),
                  ],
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
