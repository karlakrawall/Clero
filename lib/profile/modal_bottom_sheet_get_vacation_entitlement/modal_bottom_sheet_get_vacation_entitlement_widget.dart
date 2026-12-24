import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_date_field.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_get_vacation_entitlement_model.dart';
export 'modal_bottom_sheet_get_vacation_entitlement_model.dart';

class ModalBottomSheetGetVacationEntitlementWidget extends StatefulWidget {
  const ModalBottomSheetGetVacationEntitlementWidget({super.key});

  @override
  State<ModalBottomSheetGetVacationEntitlementWidget> createState() =>
      _ModalBottomSheetGetVacationEntitlementWidgetState();
}

class _ModalBottomSheetGetVacationEntitlementWidgetState
    extends State<ModalBottomSheetGetVacationEntitlementWidget> {
  late ModalBottomSheetGetVacationEntitlementModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(
        context, () => ModalBottomSheetGetVacationEntitlementModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.light_mode_outlined,
        title: 'Need help with your vacation entitlement?',
        button: _model.vacationEntitlementOP
            ? CleroButton(text: 'Save & Confirm', onPressed: _save)
            : CleroButton(text: 'Calculate', onPressed: _calculate),
        children: [
          CleroDateField(
            label: 'When is your birthday?',
            date: _model.datePicked1,
            onPick: _pickBirthday,
          ),
          CleroDateField(
            label: 'When is your technical entry date at Swiss?',
            date: _model.datePicked2,
            onPick: _pickEntryDate,
          ),
          if (_model.vacationEntitlementOP)
            CleroHighlight(
              name: 'Your vacatione entitlement is',
              value: '${valueOrDefault<String>(
                _model.vacationEntitlementOutput,
                '""',
              )} %',
            ),
        ],
      );

  Future<void> _pickBirthday() async {
    final picked = await showCleroDatePicker(
      context,
      firstDate: DateTime(1900),
      lastDate: getCurrentTimestamp,
    );
    if (picked != null) {
      _model.datePicked1 = picked;
    } else if (_model.datePicked1 != null) {
      _model.datePicked1 = getCurrentTimestamp;
    }
    _model.birthdayIsSet = true;
    _model.vacationEntitlementOP = false;
    safeSetState(() {});
  }

  Future<void> _pickEntryDate() async {
    final picked = await showCleroDatePicker(
      context,
      firstDate: DateTime(1900),
      lastDate: getCurrentTimestamp,
    );
    if (picked != null) {
      _model.datePicked2 = picked;
    } else if (_model.datePicked2 != null) {
      _model.datePicked2 = getCurrentTimestamp;
    }
    _model.entryDateIsSet = true;
    _model.vacationEntitlementOP = false;
    safeSetState(() {});
  }

  Future<void> _calculate() async {
    if (!_model.birthdayIsSet || !_model.entryDateIsSet) {
      return;
    }
    _model.vacationEntitlementOutput = await actions.calculatePercentage(
      dateTimeFormat("d/M/y", _model.datePicked1),
      dateTimeFormat("d/M/y", _model.datePicked2),
    );
    _model.vacationEntitlementOP = true;
    safeSetState(() {});
  }

  Future<void> _save() async {
    await currentUserReference!.update(createUsersRecordData(
      vacationeEntitlement: _model.vacationEntitlementOutput,
    ));
    Navigator.pop(context);
  }
}
