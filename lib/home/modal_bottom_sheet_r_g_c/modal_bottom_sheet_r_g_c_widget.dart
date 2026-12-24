import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/custom_code/actions/index.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_r_g_c/modal_bottom_sheet_add_r_g_c_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_r_g_c_model.dart';
export 'modal_bottom_sheet_r_g_c_model.dart';

class ModalBottomSheetRGCWidget extends StatefulWidget {
  const ModalBottomSheetRGCWidget({super.key});

  @override
  State<ModalBottomSheetRGCWidget> createState() =>
      _ModalBottomSheetRGCWidgetState();
}

class _ModalBottomSheetRGCWidgetState extends State<ModalBottomSheetRGCWidget> {
  late ModalBottomSheetRGCModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetRGCModel());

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
              valueOrDefault(currentUserDocument?.recencyDateRGC, '');
          final month = valueOrDefault(currentUserDocument?.lastMonthRGC, '');
          final year = valueOrDefault(currentUserDocument?.lastYearRGC, '');
          return CleroExpirySheet(
            title: 'Recurrent Training',
            status: functions.getRecencyStatusRGC(validUntil),
            date: validUntil,
            rows: [
              CleroDetailRow(
                'Last RGC',
                '$month $year',
                icon: Icons.menu_book_rounded,
              ),
              CleroDetailRow(
                'Grace Period',
                // Not the saved one, which can be from before a correction.
                calculateGracePeriod(month),
                icon: Icons.date_range_outlined,
              ),
              CleroDetailRow(
                'Valid until',
                validUntil,
                icon: Icons.hourglass_empty_rounded,
              ),
            ],
            deadline: functions.getRecencyFPDeadline(validUntil),
            updateText: 'Update Last RGC',
            updateSheet: ModalBottomSheetAddRGCWidget(),
          );
        },
      );
}
