import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// The sheet with the details of something that expires, such as a recency.
class CleroExpirySheet extends StatelessWidget {
  const CleroExpirySheet({
    super.key,
    required this.title,
    required this.status,
    required this.date,
    required this.rows,
    this.deadline,
    this.note,
    required this.updateText,
    required this.updateSheet,
  });

  final String title;

  /// Such as "Expires soon".
  final String status;

  /// The expiry date as dd.MM.yyyy. It decides the colour of the [status].
  final String date;
  final List<Widget> rows;

  /// The "Deadline for FP".
  final String? deadline;

  /// An explanation below the [rows].
  final Widget? note;
  final String updateText;

  /// The sheet that opens to enter a new date.
  final Widget updateSheet;

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.alarm_rounded,
        title: title,
        closeText: 'Close',
        button: CleroButton(
          text: updateText,
          onPressed: () async {
            Navigator.pop(context);
            await showCleroSheet(context, updateSheet);
          },
        ),
        children: [
          Center(child: _status()),
          CleroCard(rows: rows),
          if (deadline != null)
            CleroHighlight(name: 'Deadline for FP', value: deadline!),
          if (note != null) note!,
        ],
      );

  // The text stays dark, because white on orange is hard to read.
  Widget _status() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: CleroColors.surface,
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.0,
              height: 10.0,
              decoration: BoxDecoration(
                color: functions.getProgressBarColor(date),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8.0),
            Flexible(child: Text(status, style: CleroText.bodySemiBold)),
          ],
        ),
      );
}
