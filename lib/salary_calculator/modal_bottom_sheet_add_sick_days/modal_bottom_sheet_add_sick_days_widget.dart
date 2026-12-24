import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_sick_days_model.dart';
export 'modal_bottom_sheet_add_sick_days_model.dart';

class ModalBottomSheetAddSickDaysWidget extends StatefulWidget {
  const ModalBottomSheetAddSickDaysWidget({super.key});

  @override
  State<ModalBottomSheetAddSickDaysWidget> createState() =>
      _ModalBottomSheetAddSickDaysWidgetState();
}

class _ModalBottomSheetAddSickDaysWidgetState
    extends State<ModalBottomSheetAddSickDaysWidget> {
  late ModalBottomSheetAddSickDaysModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddSickDaysModel());

    _model.paidSickDaysTextController ??= TextEditingController();
    _model.paidSickDaysFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.attach_money_rounded,
        title: 'How many days were you sick?',
        button: CleroButton(
          text: 'Save',
          onPressed: () async {
            _model.flightHours = await actions.calculateFlightHoursFromDays(
              _model.paidSickDaysTextController.text,
            );
            await UserFlightsRecord.collection
                .doc()
                .set(createUserFlightsRecordData(
                  flightId: 'Sick',
                  origin: 'Sick',
                  destination: _model.paidSickDaysTextController.text,
                  duration: _model.flightHours,
                  returnFlightId: 'X',
                  userId: currentUserUid,
                  addedAt: getCurrentTimestamp,
                ));
            Navigator.pop(context);
            safeSetState(() {});
          },
        ),
        children: [
          CleroTextField(
            label: 'Paid sick days',
            controller: _model.paidSickDaysTextController,
            focusNode: _model.paidSickDaysFocusNode,
            autofocus: true,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            maxLength: 4,
          ),
        ],
      );
}
