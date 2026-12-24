import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_recency_a320/modal_bottom_sheet_add_recency_a320_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_recency_a320_model.dart';
export 'modal_bottom_sheet_recency_a320_model.dart';

class ModalBottomSheetRecencyA320Widget extends StatefulWidget {
  const ModalBottomSheetRecencyA320Widget({super.key});

  @override
  State<ModalBottomSheetRecencyA320Widget> createState() =>
      _ModalBottomSheetRecencyA320WidgetState();
}

class _ModalBottomSheetRecencyA320WidgetState
    extends State<ModalBottomSheetRecencyA320Widget> {
  late ModalBottomSheetRecencyA320Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetRecencyA320Model());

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
          final recencyDate =
              valueOrDefault(currentUserDocument?.recencyDateA320, '');
          final month =
              valueOrDefault(currentUserDocument?.lastLandingMonthA320, '');
          final year =
              valueOrDefault(currentUserDocument?.lastLandingYearA320, '');
          return CleroExpirySheet(
            title: 'Recency Airbus 320',
            status: functions.getRecencyStatusText(recencyDate),
            date: recencyDate,
            rows: [
              CleroDetailRow(
                'Last Landing',
                '$month $year',
                icon: Icons.flight_land_rounded,
              ),
              CleroDetailRow(
                'Recent until',
                recencyDate,
                icon: Icons.hourglass_empty_rounded,
              ),
            ],
            deadline: functions.getRecencyFPDeadline(recencyDate),
            updateText: 'Update Last Landing',
            updateSheet: ModalBottomSheetAddRecencyA320Widget(),
          );
        },
      );
}
