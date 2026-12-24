import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_date_field.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_medical_date_model.dart';
export 'modal_bottom_sheet_add_medical_date_model.dart';

class ModalBottomSheetAddMedicalDateWidget extends StatefulWidget {
  const ModalBottomSheetAddMedicalDateWidget({super.key});

  @override
  State<ModalBottomSheetAddMedicalDateWidget> createState() =>
      _ModalBottomSheetAddMedicalDateWidgetState();
}

class _ModalBottomSheetAddMedicalDateWidgetState
    extends State<ModalBottomSheetAddMedicalDateWidget> {
  late ModalBottomSheetAddMedicalDateModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddMedicalDateModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.medical_information_rounded,
        title: 'When was your last medical check with Swiss?',
        button: CleroButton(text: 'Save', onPressed: _save),
        children: [
          CleroDateField(date: _model.datePicked, onPick: _pickDate),
        ],
      );

  Future<void> _pickDate() async {
    final picked = await showCleroDatePicker(
      context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2050),
    );
    if (picked != null) {
      _model.datePicked = picked;
    } else if (_model.datePicked != null) {
      _model.datePicked = getCurrentTimestamp;
    }
    _model.birthdayIsSet = true;
    _model.vacationEntitlementOP = false;
    safeSetState(() {});
  }

  Future<void> _save() async {
    _model.formatededicalDate = await actions.formatMedicalDate(
      dateTimeFormat("d/M/y", _model.datePicked),
    );
    await currentUserReference!.update(createUsersRecordData(
      medicalDate: _model.formatededicalDate,
    ));
    _model.medicalDeadline = await actions.addFiveYearsToDate(
      dateTimeFormat("d/M/y", _model.datePicked),
    );
    _model.formatedMedicalDeadline = await actions.formatMedicalDate(
      _model.medicalDeadline!,
    );
    await currentUserReference!.update(createUsersRecordData(
      medicalDeadline: _model.formatedMedicalDeadline,
    ));
    Navigator.pop(context);
    safeSetState(() {});
  }
}
