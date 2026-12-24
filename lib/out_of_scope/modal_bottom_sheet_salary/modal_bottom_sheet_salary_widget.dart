import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_salary_model.dart';
export 'modal_bottom_sheet_salary_model.dart';

class ModalBottomSheetSalaryWidget extends StatefulWidget {
  const ModalBottomSheetSalaryWidget({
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
  State<ModalBottomSheetSalaryWidget> createState() =>
      _ModalBottomSheetSalaryWidgetState();
}

class _ModalBottomSheetSalaryWidgetState
    extends State<ModalBottomSheetSalaryWidget> {
  late ModalBottomSheetSalaryModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetSalaryModel());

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
            'To provide accurate salary predictions, please add your base salary and vacation entitlement. This helps to calculate your earnings based on your flights and block hours.',
            textAlign: TextAlign.center,
            style: CleroText.body,
          ),
        ],
      );
}
