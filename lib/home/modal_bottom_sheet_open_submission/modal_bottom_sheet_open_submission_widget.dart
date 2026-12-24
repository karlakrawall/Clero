import '/components/clero_card.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'modal_bottom_sheet_open_submission_model.dart';
export 'modal_bottom_sheet_open_submission_model.dart';

class ModalBottomSheetOpenSubmissionWidget extends StatefulWidget {
  const ModalBottomSheetOpenSubmissionWidget({super.key});

  @override
  State<ModalBottomSheetOpenSubmissionWidget> createState() =>
      _ModalBottomSheetOpenSubmissionWidgetState();
}

class _ModalBottomSheetOpenSubmissionWidgetState
    extends State<ModalBottomSheetOpenSubmissionWidget> {
  late ModalBottomSheetOpenSubmissionModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ModalBottomSheetOpenSubmissionModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.lightbulb_outline_sharp,
        title: 'GP Submission Now Open!',
        children: [
          CleroCard(
            rows: [
              _row(
                Icons.calendar_month_outlined,
                '18.04. – 26.04. 2025',
                Text('01.05. – 31.06.2025', style: CleroText.body),
              ),
              _row(
                Icons.rule_outlined,
                'Minimum 5 consecutive days required.',
                Text(
                  'Exception: If your request includes a weekend (Saturday/Sunday), then a minimum of 3 consecutive days is allowed.',
                  style: CleroText.help,
                ),
              ),
            ],
          ),
          const CleroHighlight(name: 'Deadline', value: '22.06.2025'),
        ],
      );

  Widget _row(IconData icon, String text, Widget more) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24.0, color: CleroColors.violet),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: CleroText.body),
                  const SizedBox(height: 8.0),
                  more,
                ],
              ),
            ),
          ],
        ),
      );
}
