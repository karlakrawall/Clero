import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_drop_down.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_recency_a320_model.dart';
export 'modal_bottom_sheet_add_recency_a320_model.dart';

class ModalBottomSheetAddRecencyA320Widget extends StatefulWidget {
  const ModalBottomSheetAddRecencyA320Widget({super.key});

  @override
  State<ModalBottomSheetAddRecencyA320Widget> createState() =>
      _ModalBottomSheetAddRecencyA320WidgetState();
}

class _ModalBottomSheetAddRecencyA320WidgetState
    extends State<ModalBottomSheetAddRecencyA320Widget> {
  late ModalBottomSheetAddRecencyA320Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddRecencyA320Model());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.flight_land,
        title: 'When was your last landing with Airbus 320?',
        button: CleroButton(text: 'Save', onPressed: _save),
        children: [
          AuthUserStreamWidget(
            builder: (context) => CleroDropDown(
              label: 'Select month',
              controller: _model.dropDownValueController1 ??=
                  FormFieldController<String>(
                _model.dropDownValue1 ??= valueOrDefault(
                    currentUserDocument?.lastLandingMonthA320, ''),
              ),
              options: cleroMonths,
              onChanged: (val) =>
                  safeSetState(() => _model.dropDownValue1 = val),
            ),
          ),
          AuthUserStreamWidget(
            builder: (context) => CleroDropDown(
              label: 'Select year',
              controller: _model.dropDownValueController2 ??=
                  FormFieldController<String>(
                _model.dropDownValue2 ??= functions
                    .initialYear(currentUserDocument?.lastLandingYearA320),
              ),
              options: functions.yearOptions(),
              onChanged: (val) =>
                  safeSetState(() => _model.dropDownValue2 = val),
            ),
          ),
        ],
      );

  Future<void> _save() async {
    final month = _model.dropDownValue1;
    final year = _model.dropDownValue2;
    if (month == null || month == '' || year == null || year == '') {
      return;
    }
    _model.recencyDateA320 = await actions.calculateRecencyDate(month, year);
    await currentUserReference!.update(createUsersRecordData(
      recencyDateA320: _model.recencyDateA320,
      lastLandingMonthA320: month,
      lastLandingYearA320: year,
    ));
    Navigator.pop(context);
    safeSetState(() {});
  }
}
