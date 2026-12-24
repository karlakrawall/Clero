import '';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_detail_page.dart';
import '/components/clero_notice.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'result_model.dart';
export 'result_model.dart';

class ResultWidget extends StatefulWidget {
  const ResultWidget({
    super.key,
    required this.requestDeadline,
    required this.daysRemaining,
    required this.selectedDate,
    required this.submissionOpensIn,
    bool? requestTypeFR,
    bool? requestTypeSTF,
    bool? requestTypeLTF,
    required this.submissionOpen,
  })  : this.requestTypeFR = requestTypeFR ?? false,
        this.requestTypeSTF = requestTypeSTF ?? false,
        this.requestTypeLTF = requestTypeLTF ?? false;

  final String? requestDeadline;
  final String? daysRemaining;
  final String? selectedDate;
  final String? submissionOpensIn;
  final bool requestTypeFR;
  final bool requestTypeSTF;
  final bool requestTypeLTF;
  final String? submissionOpen;

  static String routeName = 'Result';
  static String routePath = '/result';

  @override
  State<ResultWidget> createState() => _ResultWidgetState();
}

class _ResultWidgetState extends State<ResultWidget> {
  late ResultModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ResultModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submissionOpens =
        widget.submissionOpen == 'false' && widget.submissionOpensIn != 'N/A';
    final submissionIsOpen =
        widget.submissionOpen == 'true' && widget.requestTypeSTF;

    return CleroDetailPage(
      scaffoldKey: scaffoldKey,
      title: 'Result',
      onBack: () => context.goNamed(
        DeadlineCalculatorWidget.routeName,
        extra: <String, dynamic>{
          kTransitionInfoKey: TransitionInfo(
            hasTransition: true,
            transitionType: PageTransitionType.fade,
            duration: Duration(milliseconds: 0),
          ),
        },
      ),
      children: [
        _deadline(),
        if (submissionOpens)
          CleroNotice(
            icon: Icons.lightbulb_outline_sharp,
            text: 'Submission opens '
                '${valueOrDefault<String>(widget.submissionOpensIn, 'N/A')}',
          ),
        if (submissionIsOpen)
          const CleroNotice(
            icon: Icons.lightbulb_outline_sharp,
            text: 'Submission is already open!',
          ),
        CleroCard(
          rows: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Your request', style: CleroText.sectionTitle),
            ),
            if (widget.requestTypeLTF)
              const CleroDetailRow('Request type', 'Long-term Freeday'),
            if (widget.requestTypeSTF)
              const CleroDetailRow('Request type', 'Short-term Freeday'),
            if (widget.requestTypeFR)
              const CleroDetailRow('Request type', 'Flight Request'),
            CleroDetailRow(
              'Date',
              valueOrDefault<String>(widget.selectedDate, '""'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _deadline() {
    final isMissed =
        widget.requestDeadline == 'You have missed the deadline...';
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: CleroColors.nightViolet,
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Deadline',
            textAlign: TextAlign.center,
            style: CleroText.sectionTitle.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 12.0),
          if (isMissed)
            Text(
              widget.requestDeadline!,
              textAlign: TextAlign.center,
              style: CleroText.cardTitle.copyWith(color: Colors.white),
            )
          else
            // Large system text shrinks to keep the date on one line.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valueOrDefault<String>(widget.requestDeadline, 'Invalid'),
                style: CleroText.deadlineDate.copyWith(color: Colors.white),
              ),
            ),
          if (widget.daysRemaining != 'N/A')
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                valueOrDefault<String>(widget.daysRemaining, 'INVALID'),
                textAlign: TextAlign.center,
                style: CleroText.body.copyWith(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w600,
                  color: CleroColors.lilacText,
                ),
              ),
            ),
          if (!isMissed)
            Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: CleroButton.white(
                text: 'Add to calendar',
                showSpinner: false,
                onPressed: () => actions.addToDeviceCalendar(
                  widget.requestTypeFR,
                  widget.requestTypeSTF,
                  widget.requestTypeLTF,
                  widget.requestDeadline!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
