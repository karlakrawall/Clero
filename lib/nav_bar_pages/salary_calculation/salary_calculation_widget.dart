import '';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_amount_row.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_columns.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_sheet.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/out_of_scope/modal_bottom_sheet_salary/modal_bottom_sheet_salary_widget.dart';
import '/salary_calculator/modal_bottom_sheet_add_block_hours/modal_bottom_sheet_add_block_hours_widget.dart';
import '/salary_calculator/modal_bottom_sheet_add_sick_days/modal_bottom_sheet_add_sick_days_widget.dart';
import '/salary_calculator/salary_details_form.dart';
import '/salary_calculator/salary_fields.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'salary_calculation_model.dart';
export 'salary_calculation_model.dart';

class SalaryCalculationWidget extends StatefulWidget {
  const SalaryCalculationWidget({super.key});

  static String routeName = 'SalaryCalculation';
  static String routePath = '/salaryCalculation';

  @override
  State<SalaryCalculationWidget> createState() =>
      _SalaryCalculationWidgetState();
}

class _SalaryCalculationWidgetState extends State<SalaryCalculationWidget> {
  late SalaryCalculationModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final _flightsStream = queryUserFlightsRecord(
    queryBuilder: (userFlightsRecord) =>
        userFlightsRecord.where('user_id', isEqualTo: currentUserUid),
  );

  static const _airports = [
    'GRU', 'LAX', 'SFO', 'ORD', 'MIA', 'BOS', 'JFK', 'EWR', 'IAD', 'YYZ', //
    'YUL', 'JNB', 'DXB', 'BOM', 'DEL', 'BKK', 'SIN', 'HKG', 'PVG', 'ICN', 'NRT',
  ];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SalaryCalculationModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Future<void> _openSheet(Widget sheet) async {
    await showCleroSheet(context, sheet);
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserFlightsRecord>>(
      stream: _flightsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: CleroColors.background,
            body: _loading(),
          );
        }
        final flights = snapshot.data!;

        return CleroTabPage(
          scaffoldKey: scaffoldKey,
          tab: CleroTab.earnings,
          sections: [
            CleroSection(
              title: '1. Salary Specifications',
              action: Row(
                children: [
                  AuthUserStreamWidget(builder: (context) => _editButton()),
                  CleroIconButton(
                    icon: Icons.info_outline_rounded,
                    label: 'About salary specifications',
                    onPressed: () => _openSheet(
                      ModalBottomSheetSalaryWidget(
                        requestTypeOutput: '',
                        selectedDateOutput: '',
                        daysRemainingOutput: '',
                        submissionOpenOutput: false,
                        submissionOpensInOutput: '',
                        calculatedDeadlineOutput: '',
                        showWarningTextRadioOutput: false,
                        showWarningTextDateOutput: false,
                      ),
                    ),
                  ),
                ],
              ),
              child: AuthUserStreamWidget(builder: (context) => _salary()),
            ),
          ],
          // The wider side has room for all buttons in one row.
          sideBySideFrom: 1100.0,
          isSideWider: true,
          sideSections: [
            CleroSection(
              title: '2. Working Hours',
              action: flights.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => actions.deleteAllFlights(currentUserUid),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44.0, 44.0),
                        // As high as the header beside it on a tablet.
                        tapTargetSize: isTabletSize(context)
                            ? MaterialTapTargetSize.shrinkWrap
                            : null,
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      ),
                      child: Text(
                        'Delete all',
                        style: CleroText.bodyBold.copyWith(
                          fontSize: 15.0,
                          color: CleroColors.danger,
                        ),
                      ),
                    ),
              child: _workingHours(flights),
            ),
          ],
          button: AuthUserStreamWidget(
            builder: (context) => _calculateButton(flights),
          ),
        );
      },
    );
  }

  String get _baseSalary => currentUserDocument?.baseSalary ?? '';

  String get _vacation => currentUserDocument?.vacationeEntitlement ?? '';

  bool get _isSalaryComplete =>
      isSalaryValueFilledIn(_baseSalary) && isSalaryValueFilledIn(_vacation);

  /// Opens both salary fields, or closes them without saving.
  Widget _editButton() {
    if (!_isSalaryComplete) {
      return const SizedBox.shrink();
    }
    return CleroIconButton(
      icon: _model.isEditingSalary ? Icons.close_rounded : Icons.edit_outlined,
      label: _model.isEditingSalary
          ? 'Cancel editing'
          : 'Edit salary specifications',
      color: CleroColors.violet,
      onPressed: () =>
          safeSetState(() => _model.isEditingSalary = !_model.isEditingSalary),
    );
  }

  Widget _salary() => CleroCard(
        rows: [
          if (_isSalaryComplete && !_model.isEditingSalary) ...[
            CleroAmountRow(
              title: 'Base Salary',
              amount: _baseSalary,
              unit: 'CHF',
            ),
            CleroAmountRow(
              title: 'Vacation Entitlement',
              amount: _vacation,
              unit: '%',
            ),
          ] else
            SalaryDetailsForm(
              baseSalary:
                  isSalaryValueFilledIn(_baseSalary) ? _baseSalary : null,
              vacation: isSalaryValueFilledIn(_vacation) ? _vacation : null,
              onSaved: () => safeSetState(() => _model.isEditingSalary = false),
            ),
        ],
      );

  Widget _calculateButton(List<UserFlightsRecord> flights) {
    final missing = [
      if (!isSalaryValueFilledIn(_baseSalary)) 'base salary',
      if (!isSalaryValueFilledIn(_vacation)) 'vacation entitlement',
    ];
    // The changes are not saved yet.
    if (missing.isEmpty && _model.isEditingSalary) {
      missing.add('changes');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Save your ${missing.join(' and ')} first.',
              textAlign: TextAlign.center,
              style: CleroText.caption,
            ),
          ),
        CleroButton(
          text: 'Calculate Earnings',
          onPressed: missing.isEmpty ? () => _calculateEarnings(flights) : null,
        ),
      ],
    );
  }

  Widget _workingHours(List<UserFlightsRecord> flights) {
    return CleroCard(
      rows: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buttonRow([
                _CategoryButton(
                  text: 'Add flights',
                  isSelected: _model.addFlights,
                  onTap: () {
                    _model.addFlights = !_model.addFlights;
                    safeSetState(() {});
                  },
                ),
                _CategoryButton(
                  text: 'Add block hours',
                  onTap: () =>
                      _openSheet(ModalBottomSheetAddBlockHoursWidget()),
                ),
                _CategoryButton(
                  text: 'Add RGC',
                  onTap: () => UserFlightsRecord.collection
                      .doc()
                      .set(createUserFlightsRecordData(
                        flightId: 'RGC',
                        origin: 'RGC',
                        destination: '3',
                        duration: '12:00',
                        returnFlightId: 'X',
                        userId: currentUserUid,
                        addedAt: getCurrentTimestamp,
                      )),
                ),
                _CategoryButton(
                  text: 'Add sick days',
                  onTap: () => _openSheet(ModalBottomSheetAddSickDaysWidget()),
                ),
              ]),
              if (_model.addFlights) ...[
                const SizedBox(height: 12.0),
                _buttonRow(
                  [
                    for (final airport in _airports)
                      _AirportButton(
                        airport: airport,
                        onTap: () =>
                            actions.addUserFlights(currentUserUid, airport),
                      ),
                  ],
                  minWidth: 96.0,
                ),
              ],
              if (flights.isNotEmpty) _schedule(flights.byDateAdded),
            ],
          ),
        ),
      ],
    );
  }

  /// Scrolls sideways on a phone. A tablet has room for all [buttons], in
  /// columns of the same width if they have a [minWidth].
  Widget _buttonRow(List<Widget> buttons, {double? minWidth}) {
    const gap = 8.0;
    if (!isTabletSize(context)) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(children: buttons.divide(const SizedBox(width: gap))),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double? width;
          if (minWidth != null) {
            final scaled = MediaQuery.textScalerOf(context).scale(minWidth);
            final columns = (constraints.maxWidth + gap) ~/ (scaled + gap);
            // Rounded down, so that the last one of a row still fits.
            width =
                ((constraints.maxWidth + gap) / columns - gap).floorToDouble();
          }
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final button in buttons)
                SizedBox(width: width, child: button),
            ],
          );
        },
      ),
    );
  }

  Widget _schedule(List<UserFlightsRecord> entries) => Container(
        margin: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        decoration: BoxDecoration(
          color: CleroColors.background,
          borderRadius: BorderRadius.circular(14.0),
        ),
        child: Column(
          children: [
            for (final (index, entry) in entries.indexed) ...[
              if (index > 0)
                Container(height: 1.0, color: CleroColors.panelLine),
              _ScheduleRow(entry: entry),
            ],
          ],
        ),
      );

  Widget _loading() => const Center(
        child: SizedBox(
          width: 50.0,
          height: 50.0,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(CleroColors.violet),
          ),
        ),
      );

  Future<void> _calculateEarnings(List<UserFlightsRecord> flights) async {
    _model.totalFlightHours = await actions.sumFlightDurationsAsDouble(
      flights.map((e) => e.duration).toList(),
    );
    _model.salaryForBlockHours = await actions.calculateSalaryForBlockHours(
      _model.totalFlightHours!,
      _baseSalary,
    );
    _model.vacationPayment = await actions.calculateVacationPayment(
      _model.totalFlightHours!,
      _baseSalary,
      _vacation,
    );
    _model.totalSalary = await actions.calculateTotalSalary(
      _model.salaryForBlockHours!,
      _model.vacationPayment!,
    );
    if (!mounted) {
      return;
    }

    context.goNamed(
      ResultEarningsWidget.routeName,
      queryParameters: {
        'totalFlightHours': serializeParam(
          _model.totalFlightHours,
          ParamType.double,
        ),
        'vacationPayment': serializeParam(
          _model.vacationPayment,
          ParamType.double,
        ),
        'totalSalary': serializeParam(
          _model.totalSalary,
          ParamType.double,
        ),
        'salaryPerBlockHours': serializeParam(
          _model.salaryForBlockHours,
          ParamType.double,
        ),
      }.withoutNulls,
      extra: <String, dynamic>{
        kTransitionInfoKey: TransitionInfo(
          hasTransition: true,
          transitionType: PageTransitionType.rightToLeft,
        ),
      },
    );
    safeSetState(() {});
  }
}

/// A way to add working hours. While selected, it shows a minus.
class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.text,
    required this.onTap,
    this.isSelected = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => Material(
        color: isSelected ? CleroColors.violet : CleroColors.violetTint,
        borderRadius: BorderRadius.circular(14.0),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? Icons.remove_rounded : Icons.add_rounded,
                  size: 20.0,
                  color: isSelected ? Colors.white : CleroColors.violet,
                ),
                const SizedBox(width: 6.0),
                Text(
                  text,
                  // Small enough for the third button to show at the edge, so
                  // that people see that the row scrolls.
                  style: CleroText.bodyBold.copyWith(
                    fontSize: 15.0,
                    color: isSelected ? Colors.white : CleroColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _AirportButton extends StatelessWidget {
  const _AirportButton({required this.airport, required this.onTap});

  final String airport;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: CleroColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.0),
          side: const BorderSide(color: CleroColors.airportBorder, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48.0),
            padding: const EdgeInsets.fromLTRB(11.0, 0.0, 14.0, 0.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 24.0,
                  color: CleroColors.violet,
                ),
                const SizedBox(width: 6.0),
                Text(
                  airport,
                  style: CleroText.bodySemiBold,
                ),
              ],
            ),
          ),
        ),
      );
}

/// One entry of the schedule: a flight, or a number of RGC or sick days.
class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.entry});

  final UserFlightsRecord entry;

  @override
  Widget build(BuildContext context) {
    final isDays = entry.flightId == 'RGC' || entry.flightId == 'Sick';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: [
          _value(entry.origin, isDays ? null : 'start'),
          Expanded(
            child: isDays
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    // Hidden when large text leaves no room for it.
                    child: LayoutBuilder(
                      builder: (context, constraints) =>
                          constraints.maxWidth < 48.0
                              ? const SizedBox.shrink()
                              : ColorFiltered(
                                  colorFilter: cleroVioletInsteadOfBlack,
                                  child: Image.asset(
                                    'assets/images/FlightTo.png',
                                    height: 34.0,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                    ),
                  ),
          ),
          _value(entry.destination, isDays ? 'days' : 'end', atEnd: true),
          Container(
            width: 1.0,
            height: 40.0,
            margin: const EdgeInsets.symmetric(horizontal: 12.0),
            color: CleroColors.panelDivider,
          ),
          _value(entry.duration, 'block hours', atEnd: true),
          Transform.translate(
            offset: const Offset(10.0, 0.0),
            child: CleroIconButton(
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              onPressed: () => actions.deleteFlight(entry.reference),
            ),
          ),
        ],
      ),
    );
  }

  Widget _value(String value, String? caption, {bool atEnd = false}) => Column(
        crossAxisAlignment:
            atEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(value, style: CleroText.bodyBold),
          if (caption != null) Text(caption, style: CleroText.smallCaption),
        ],
      );
}
