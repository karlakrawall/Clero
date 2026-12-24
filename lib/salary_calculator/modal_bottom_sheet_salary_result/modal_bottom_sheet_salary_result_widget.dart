import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_salary_result_model.dart';
export 'modal_bottom_sheet_salary_result_model.dart';

class ModalBottomSheetSalaryResultWidget extends StatefulWidget {
  const ModalBottomSheetSalaryResultWidget({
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
  State<ModalBottomSheetSalaryResultWidget> createState() =>
      _ModalBottomSheetSalaryResultWidgetState();
}

class _ModalBottomSheetSalaryResultWidgetState
    extends State<ModalBottomSheetSalaryResultWidget> {
  late ModalBottomSheetSalaryResultModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetSalaryResultModel());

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
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                    text:
                        'We calculate your salary based on the following factors:\n\n'),
                TextSpan(text: 'Base Salary: ', style: CleroText.bodyBold),
                TextSpan(text: 'Your fixed monthly salary.\n\n'),
                TextSpan(text: 'Block Hours: ', style: CleroText.bodyBold),
                TextSpan(text: 'The total number of hours you worked.\n\n'),
                TextSpan(text: 'Hourly Rate: ', style: CleroText.bodyBold),
                TextSpan(text: 'Your base salary divided by 90.\n\n'),
                TextSpan(
                    text: 'Salary for Block Hours:', style: CleroText.bodyBold),
                TextSpan(
                    text:
                        ' Your hourly rate multiplied by the block hours.\n\n'),
                TextSpan(text: 'Vacation Pay: ', style: CleroText.bodyBold),
                TextSpan(
                    text:
                        'A percentage of your salary for block hours, based on your vacation entitlement.\n\n'),
                TextSpan(
                    text:
                        '💰 Total Salary = Salary for Block Hours + Vacation Pay',
                    style: CleroText.bodyBold),
              ],
            ),
            style: CleroText.body,
          ),
        ],
      );
}
