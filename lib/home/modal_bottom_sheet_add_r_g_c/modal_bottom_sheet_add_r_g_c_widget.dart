import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_drop_down.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/home/rgc_aircraft/rgc_aircraft_sheet.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_r_g_c_model.dart';
export 'modal_bottom_sheet_add_r_g_c_model.dart';

class ModalBottomSheetAddRGCWidget extends StatefulWidget {
  const ModalBottomSheetAddRGCWidget({super.key});

  @override
  State<ModalBottomSheetAddRGCWidget> createState() =>
      _ModalBottomSheetAddRGCWidgetState();
}

class _ModalBottomSheetAddRGCWidgetState
    extends State<ModalBottomSheetAddRGCWidget> {
  late ModalBottomSheetAddRGCModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddRGCModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.menu_book_rounded,
        title: 'When was your last Recurrent Training?',
        button: CleroButton(text: 'Save', onPressed: _save),
        children: [
          AuthUserStreamWidget(
            builder: (context) => CleroDropDown(
              label: 'Select month',
              controller: _model.monthValueController ??=
                  FormFieldController<String>(
                _model.monthValue ??=
                    valueOrDefault(currentUserDocument?.lastMonthRGC, ''),
              ),
              options: cleroMonths,
              onChanged: (val) => safeSetState(() => _model.monthValue = val),
            ),
          ),
          AuthUserStreamWidget(
            builder: (context) => CleroDropDown(
              label: 'Select year',
              controller: _model.yearValueController ??=
                  FormFieldController<String>(
                _model.yearValue ??=
                    functions.initialYear(currentUserDocument?.lastYearRGC),
              ),
              options: functions.yearOptions(),
              onChanged: (val) => safeSetState(() => _model.yearValue = val),
            ),
          ),
        ],
      );

  Future<void> _save() async {
    final month = _model.monthValue;
    final year = _model.yearValue;
    if (month == null || month == '' || year == null || year == '') {
      return;
    }
    _model.recencyDateRGC = await actions.calculateRecencyDateRGC(month, year);
    _model.gracePeriod = actions.calculateGracePeriod(month);
    await currentUserReference!.update(createUsersRecordData(
      lastMonthRGC: month,
      lastYearRGC: year,
      recencyDateRGC: _model.recencyDateRGC,
      rgcGracePeriod: _model.gracePeriod,
    ));
    if (!mounted) {
      return;
    }
    Navigator.pop(context);
    await showCleroSheet(context, RgcAircraftSheet(month: month, year: year));
  }
}
