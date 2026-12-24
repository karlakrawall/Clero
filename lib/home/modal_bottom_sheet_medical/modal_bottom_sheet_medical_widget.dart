import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_medical_date/modal_bottom_sheet_add_medical_date_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_medical_model.dart';
export 'modal_bottom_sheet_medical_model.dart';

class ModalBottomSheetMedicalWidget extends StatefulWidget {
  const ModalBottomSheetMedicalWidget({super.key});

  @override
  State<ModalBottomSheetMedicalWidget> createState() =>
      _ModalBottomSheetMedicalWidgetState();
}

class _ModalBottomSheetMedicalWidgetState
    extends State<ModalBottomSheetMedicalWidget> {
  late ModalBottomSheetMedicalModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetMedicalModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthUserStreamWidget(
        builder: (context) {
          final validUntil =
              valueOrDefault(currentUserDocument?.medicalDeadline, '');
          return CleroExpirySheet(
            title: 'Medical',
            status: functions.getMedicalStatusText(validUntil),
            date: validUntil,
            rows: [
              CleroDetailRow(
                'Last Medical',
                valueOrDefault(currentUserDocument?.medicalDate, ''),
                icon: Icons.menu_book_rounded,
              ),
              CleroDetailRow(
                'Valid until',
                validUntil,
                icon: Icons.hourglass_empty_rounded,
              ),
            ],
            updateText: 'Update Last Medical',
            updateSheet: ModalBottomSheetAddMedicalDateWidget(),
          );
        },
      );
}
