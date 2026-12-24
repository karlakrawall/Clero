import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_recency_boeing/modal_bottom_sheet_add_recency_boeing_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_recency_boeing_model.dart';
export 'modal_bottom_sheet_recency_boeing_model.dart';

class ModalBottomSheetRecencyBoeingWidget extends StatefulWidget {
  const ModalBottomSheetRecencyBoeingWidget({super.key});

  @override
  State<ModalBottomSheetRecencyBoeingWidget> createState() =>
      _ModalBottomSheetRecencyBoeingWidgetState();
}

class _ModalBottomSheetRecencyBoeingWidgetState
    extends State<ModalBottomSheetRecencyBoeingWidget> {
  late ModalBottomSheetRecencyBoeingModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetRecencyBoeingModel());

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
              valueOrDefault(currentUserDocument?.recencyDateBeoing, '');
          final month =
              valueOrDefault(currentUserDocument?.lastLandingMonthBoeing, '');
          final year =
              valueOrDefault(currentUserDocument?.lastLandingYearBoeing, '');
          return CleroExpirySheet(
            title: 'Recency Boeing 777',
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
            updateSheet: ModalBottomSheetAddRecencyBoeingWidget(),
          );
        },
      );
}
