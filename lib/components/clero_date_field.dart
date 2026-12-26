import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';

/// A white field that shows [date]. A tap anywhere on it calls [onPick].
class CleroDateField extends StatefulWidget {
  const CleroDateField({
    super.key,
    this.label,
    required this.date,
    required this.onPick,
  });

  final String? label;
  final DateTime? date;
  final VoidCallback onPick;

  @override
  State<CleroDateField> createState() => _CleroDateFieldState();
}

class _CleroDateFieldState extends State<CleroDateField> {
  @override
  void didUpdateWidget(CleroDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.date != oldWidget.date) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          const SheetEntryChanged().dispatch(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 8.0),
              child: Text(widget.label!, style: CleroText.bodySemiBold),
            ),
          Semantics(
            button: true,
            label: 'Open calendar',
            child: Material(
              color: CleroColors.surface,
              borderRadius: BorderRadius.circular(16.0),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onPick,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 64.0),
                  padding: const EdgeInsets.fromLTRB(16.0, 10.0, 10.0, 10.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dateTimeFormat("d/M/y", widget.date),
                          style: CleroText.body,
                        ),
                      ),
                      _calendarIcon(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _calendarIcon() => Container(
        width: 44.0,
        height: 44.0,
        decoration: BoxDecoration(
          color: CleroColors.violetTint,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Center(
          child: Container(
            width: 24.0,
            height: 24.0,
            decoration: const BoxDecoration(
              image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage('assets/images/calendar_month.png'),
                colorFilter:
                    ColorFilter.mode(CleroColors.violet, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      );
}

/// Opens the calendar on today. Returns null if it is cancelled.
Future<DateTime?> showCleroDatePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: getCurrentTimestamp,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) => wrapInMaterialDatePickerTheme(
      context,
      child!,
      headerBackgroundColor: CleroColors.nightViolet,
      headerForegroundColor: Colors.white,
      headerTextStyle: CleroText.pageTitle,
      pickerBackgroundColor: CleroColors.surface,
      pickerForegroundColor: CleroColors.ink,
      selectedDateTimeBackgroundColor: CleroColors.violet,
      selectedDateTimeForegroundColor: Colors.white,
      actionButtonForegroundColor: CleroColors.violet,
      iconSize: 24.0,
    ),
  );
  return picked == null
      ? null
      : DateTime(picked.year, picked.month, picked.day);
}
