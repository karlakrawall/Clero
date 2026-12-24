import '/components/clero_loading.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_card.dart';
import '/components/clero_detail_page.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_navigation.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/salary_calculator/modal_bottom_sheet_salary_result/modal_bottom_sheet_salary_result_widget.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'result_earnings_model.dart';
export 'result_earnings_model.dart';

class ResultEarningsWidget extends StatefulWidget {
  const ResultEarningsWidget({
    super.key,
    required this.totalFlightHours,
    this.vacationPayment,
    this.totalSalary,
    this.salaryPerBlockHours,
    this.entries,
  });

  final double? totalFlightHours;
  final double? vacationPayment;
  final double? totalSalary;
  final double? salaryPerBlockHours;

  /// The entries known when the page opens, shown until they are loaded.
  final List<UserFlightsRecord>? entries;

  static String routeName = 'ResultEarnings';
  static String routePath = '/resultEarnings';

  @override
  State<ResultEarningsWidget> createState() => _ResultEarningsWidgetState();
}

class _ResultEarningsWidgetState extends State<ResultEarningsWidget> {
  late ResultEarningsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final _entriesStream = queryUserFlightsRecord(
    queryBuilder: (userFlightsRecord) =>
        userFlightsRecord.where('user_id', isEqualTo: currentUserUid),
  );

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ResultEarningsModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CleroDetailPage(
      scaffoldKey: scaffoldKey,
      title: 'Result',
      onBack: () => context.closePage(SalaryCalculationWidget.routeName),
      action: CleroIconButton(
        icon: Icons.info_outline_rounded,
        label: 'About the salary calculation',
        onPressed: () async {
          await showCleroSheet(
            context,
            ModalBottomSheetSalaryResultWidget(
              requestTypeOutput: '',
              selectedDateOutput: '',
              daysRemainingOutput: '',
              submissionOpenOutput: false,
              submissionOpensInOutput: '',
              calculatedDeadlineOutput: '',
              showWarningTextRadioOutput: false,
              showWarningTextDateOutput: false,
            ),
          );
          safeSetState(() {});
        },
      ),
      children: [
        CleroSection(title: 'Block hours', child: _blockHours()),
      ],
      sideChildren: [
        CleroSection(
          title: 'Estimated Salary',
          child: CleroCard.violet(
            rows: [
              CleroDetailRow(
                'Vacation payment',
                _francs(widget.vacationPayment!),
                onViolet: true,
              ),
              CleroDetailRow(
                'Salary',
                _francs(widget.salaryPerBlockHours!),
                onViolet: true,
              ),
              CleroDetailRow(
                'Total',
                _francs(widget.totalSalary!),
                onViolet: true,
                isTotal: true,
              ),
            ],
          ),
        ),
        _notice(),
      ],
    );
  }

  String _francs(double amount) => formatNumber(
        functions.roundToTwoDecimals(amount),
        formatType: FormatType.decimal,
        decimalType: DecimalType.automatic,
        currency: 'CHF ',
      );

  Widget _blockHours() => StreamBuilder<List<UserFlightsRecord>>(
        stream: _entriesStream,
        initialData: widget.entries,
        builder: (context, snapshot) => CleroCard(
          rows: [
            if (!snapshot.hasData) const CleroLoading(),
            for (final entry
                in snapshot.data?.byDateAdded ?? <UserFlightsRecord>[])
              CleroDetailRow(
                entry.flightId == 'RGC' || entry.flightId == 'Sick'
                    ? entry.origin
                    : '${entry.origin} – ${entry.destination}',
                entry.duration,
              ),
            CleroDetailRow(
              'Total',
              functions.formatFlightHours(widget.totalFlightHours!),
              isTotal: true,
            ),
          ],
        ),
      );

  Widget _notice() => Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: CleroColors.noticeTint,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 24.0,
                  color: CleroColors.violet,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text('Important Notice', style: CleroText.bodyBold),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'The actual salary is '),
                  TextSpan(
                    text: 'a rough estimation',
                    style: CleroText.bodyBold,
                  ),
                  TextSpan(text: ' and may vary. A '),
                  TextSpan(
                    text: 'deviation of ±5% ',
                    style: CleroText.bodyBold,
                  ),
                  TextSpan(text: 'is completely normal.'),
                ],
              ),
              style: CleroText.body,
            ),
          ],
        ),
      );
}
