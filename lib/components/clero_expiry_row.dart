import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

/// A row in a card with an expiry date and a bar for the time that is left.
class CleroExpiryRow extends StatelessWidget {
  const CleroExpiryRow({
    super.key,
    required this.title,
    required this.caption,
    required this.date,
    required this.onTap,
    this.onViolet = false,
  });

  final String title;
  final String caption;

  /// The expiry date as dd.MM.yyyy.
  final String date;
  final VoidCallback onTap;
  final bool onViolet;

  @override
  Widget build(BuildContext context) {
    final textColor = onViolet ? Colors.white : CleroColors.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 15.0, 16.0, 17.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Wraps the date onto its own line when the text is very large.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8.0,
              children: [
                Text(title,
                    style: CleroText.rowTitle.copyWith(color: textColor)),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: caption,
                        style: CleroText.caption.copyWith(
                          color: onViolet
                              ? CleroColors.lilacText
                              : CleroColors.slate,
                        ),
                      ),
                      const WidgetSpan(child: SizedBox(width: 8.0)),
                      TextSpan(
                        text: date,
                        style: CleroText.bodyBold.copyWith(color: textColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11.0),
            LinearPercentIndicator(
              percent: functions.getProgressBarWidth(date),
              lineHeight: 7.0,
              animation: true,
              animateFromLastPercent: true,
              progressColor:
                  functions.getProgressBarColor(date, onViolet: onViolet),
              backgroundColor:
                  onViolet ? CleroColors.violetLine : CleroColors.line,
              barRadius: const Radius.circular(4.0),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}

/// A row in a card that asks the user to add something.
class CleroAddRow extends StatelessWidget {
  const CleroAddRow({
    super.key,
    required this.title,
    required this.onTap,
    this.caption,
    this.onViolet = false,
  });

  final String title;
  final String? caption;
  final VoidCallback onTap;
  final bool onViolet;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: CleroText.rowTitle.copyWith(
                        color: onViolet ? Colors.white : CleroColors.ink,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption!,
                        style: CleroText.caption.copyWith(
                          color: onViolet
                              ? CleroColors.lilacText
                              : CleroColors.slate,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Container(
                width: 44.0,
                height: 44.0,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: onViolet
                      ? CleroColors.highlightOnViolet
                      : CleroColors.violetTint,
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 24.0,
                  color: onViolet ? Colors.white : CleroColors.violet,
                ),
              ),
            ],
          ),
        ),
      );
}
