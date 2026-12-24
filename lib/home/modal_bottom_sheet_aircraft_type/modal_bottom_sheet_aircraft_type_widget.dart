import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_aircraft_type_model.dart';
export 'modal_bottom_sheet_aircraft_type_model.dart';

class ModalBottomSheetAircraftTypeWidget extends StatefulWidget {
  const ModalBottomSheetAircraftTypeWidget({
    super.key,
    String? requestTypeOutput,
    required this.selectedDateOutput,
    required this.daysRemainingOutput,
    required this.submissionOpenOutput,
    required this.submissionOpensInOutput,
    required this.calculatedDeadlineOutput,
    bool? showWarningTextRadioOutput,
    required this.showWarningTextDateOutput,
  })  : this.requestTypeOutput = requestTypeOutput ?? '',
        this.showWarningTextRadioOutput = showWarningTextRadioOutput ?? true;

  final String requestTypeOutput;
  final String? selectedDateOutput;
  final String? daysRemainingOutput;
  final bool? submissionOpenOutput;
  final String? submissionOpensInOutput;
  final String? calculatedDeadlineOutput;
  final bool showWarningTextRadioOutput;
  final bool? showWarningTextDateOutput;

  @override
  State<ModalBottomSheetAircraftTypeWidget> createState() =>
      _ModalBottomSheetAircraftTypeWidgetState();
}

class _ModalBottomSheetAircraftTypeWidgetState
    extends State<ModalBottomSheetAircraftTypeWidget> {
  late ModalBottomSheetAircraftTypeModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAircraftTypeModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.lightbulb_outline_sharp,
        hasCross: true,
        children: [
          Text(
            'To track your recency, please add your aircraft types. This allows you to log your last flight and ensure your recency status is up to date.',
            textAlign: TextAlign.center,
            style: CleroText.body,
          ),
        ],
      );
}
