import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_recency_a330340/modal_bottom_sheet_add_recency_a330340_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_recency_a330340_model.dart';
export 'modal_bottom_sheet_recency_a330340_model.dart';

class ModalBottomSheetRecencyA330340Widget extends StatefulWidget {
  const ModalBottomSheetRecencyA330340Widget({super.key});

  @override
  State<ModalBottomSheetRecencyA330340Widget> createState() =>
      _ModalBottomSheetRecencyA330340WidgetState();
}

class _ModalBottomSheetRecencyA330340WidgetState
    extends State<ModalBottomSheetRecencyA330340Widget> {
  late ModalBottomSheetRecencyA330340Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetRecencyA330340Model());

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
              valueOrDefault(currentUserDocument?.recencyDateA330340, '');
          final month =
              valueOrDefault(currentUserDocument?.lastLandingMonthA330340, '');
          final year =
              valueOrDefault(currentUserDocument?.lastLandingYearA330340, '');
          return CleroExpirySheet(
            title: 'Recency Airbus 330/340',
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
            updateSheet: ModalBottomSheetAddRecencyA330340Widget(),
          );
        },
      );
}
