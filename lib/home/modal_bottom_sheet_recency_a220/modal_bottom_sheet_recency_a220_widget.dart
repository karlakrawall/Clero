import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_sheet.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_recency_a220/modal_bottom_sheet_add_recency_a220_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_recency_a220_model.dart';
export 'modal_bottom_sheet_recency_a220_model.dart';

class ModalBottomSheetRecencyA220Widget extends StatefulWidget {
  const ModalBottomSheetRecencyA220Widget({super.key});

  @override
  State<ModalBottomSheetRecencyA220Widget> createState() =>
      _ModalBottomSheetRecencyA220WidgetState();
}

class _ModalBottomSheetRecencyA220WidgetState
    extends State<ModalBottomSheetRecencyA220Widget> {
  late ModalBottomSheetRecencyA220Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetRecencyA220Model());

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
              valueOrDefault(currentUserDocument?.recencyDateA220, '');
          final month =
              valueOrDefault(currentUserDocument?.lastLandingMonthA220, '');
          final year =
              valueOrDefault(currentUserDocument?.lastLandingYearA220, '');
          return CleroExpirySheet(
            title: 'Recency Airbus 220',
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
            updateSheet: ModalBottomSheetAddRecencyA220Widget(),
          );
        },
      );
}
