import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/form_field_controller.dart';
import 'package:flutter/material.dart';

const cleroMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A white field with its [label] above that opens a list of [options].
class CleroDropDown extends StatelessWidget {
  const CleroDropDown({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final FormFieldController<String> controller;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 8.0),
            child: Text(label, style: CleroText.bodySemiBold),
          ),
          FlutterFlowDropDown<String>(
            controller: controller,
            options: options,
            onChanged: (value) {
              const SheetEntryChanged().dispatch(context);
              onChanged(value);
            },
            width: double.infinity,
            height: 56.0,
            textStyle: CleroText.body,
            hintText: 'Select',
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: CleroColors.slate,
              size: 24.0,
            ),
            fillColor: CleroColors.surface,
            elevation: 2.0,
            borderColor: CleroColors.airportBorder,
            borderWidth: 1.5,
            borderRadius: 14.0,
            margin: const EdgeInsetsDirectional.symmetric(horizontal: 16.0),
            hidesUnderline: true,
          ),
        ],
      );
}
