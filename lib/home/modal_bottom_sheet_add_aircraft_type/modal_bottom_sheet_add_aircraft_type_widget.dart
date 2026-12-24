import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_card.dart';
import '/components/clero_sheet.dart';
import '/components/clero_switch_row.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_add_aircraft_type_model.dart';
export 'modal_bottom_sheet_add_aircraft_type_model.dart';

class ModalBottomSheetAddAircraftTypeWidget extends StatefulWidget {
  const ModalBottomSheetAddAircraftTypeWidget({super.key});

  @override
  State<ModalBottomSheetAddAircraftTypeWidget> createState() =>
      _ModalBottomSheetAddAircraftTypeWidgetState();
}

class _ModalBottomSheetAddAircraftTypeWidgetState
    extends State<ModalBottomSheetAddAircraftTypeWidget> {
  late ModalBottomSheetAddAircraftTypeModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetAddAircraftTypeModel());

    _model.atA220Value =
        valueOrDefault<bool>(currentUserDocument?.atA220, false);
    _model.atA320Value =
        valueOrDefault<bool>(currentUserDocument?.atA320, false);
    _model.atA330340Value =
        valueOrDefault<bool>(currentUserDocument?.atA330340, false);
    _model.aTBoeingValue =
        valueOrDefault<bool>(currentUserDocument?.aTBeoing, false);
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.airplanemode_active_rounded,
        title: 'Which aircraft types do you fly?',
        children: [
          AuthUserStreamWidget(builder: (context) => _aircraftTypes()),
        ],
      );

  Widget _aircraftTypes() => CleroCard(
        rows: [
          CleroSwitchRow(
            title: 'Airbus 220',
            value: _model.atA220Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA220Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA220: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Airbus 320',
            value: _model.atA320Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA320Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA320: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Airbus 330/340',
            value: _model.atA330340Value!,
            onChanged: (isOn) async {
              safeSetState(() => _model.atA330340Value = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(atA330340: isOn));
            },
          ),
          CleroSwitchRow(
            title: 'Boeing 777',
            value: _model.aTBoeingValue!,
            onChanged: (isOn) async {
              safeSetState(() => _model.aTBoeingValue = isOn);
              await currentUserReference!
                  .update(createUsersRecordData(aTBeoing: isOn));
            },
          ),
        ],
      );
}
