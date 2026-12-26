import '/components/clero_loader.dart';
import '/components/clero_loading.dart';
import '/components/clero_navigation.dart';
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
import '/salary_calculator/entry_saved.dart';
import '/salary_calculator/hourly_rates_form.dart';
import '/salary_calculator/payslip_info_sheet.dart';
import '/salary_calculator/working_hours_form.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'dart:async';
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

  final _typeKeys = {
    for (final type in WorkingHoursType.values) type: GlobalKey(),
  };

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
        final flights = snapshot.data;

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
                    onPressed: () => _openSheet(const PayslipInfoSheet()),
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
              action: flights == null || flights.isEmpty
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
                          fontSize: 14.0,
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

  /// The saved hourly rates, or empty if there is none that can be used.
  String get _salaryRate => _usable(currentUserDocument?.hourlyRateSalary);

  String get _vacationRate => _usable(currentUserDocument?.hourlyRateVacation);

  String _usable(String? rate) => isHourlyRateFilledIn(rate) ? rate! : '';

  bool get _isSalaryComplete =>
      _salaryRate.isNotEmpty && _vacationRate.isNotEmpty;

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
              title: salaryRateName,
              amount: _salaryRate,
              unit: 'CHF',
            ),
            CleroAmountRow(
              title: vacationRateName,
              amount: _vacationRate,
              unit: 'CHF',
            ),
          ] else
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: HourlyRatesForm(
                salaryRate: _salaryRate,
                vacationRate: _vacationRate,
                onSaved: () =>
                    safeSetState(() => _model.isEditingSalary = false),
              ),
            ),
        ],
      );

  Widget _calculateButton(List<UserFlightsRecord>? flights) {
    final missing = [
      if (_salaryRate.isEmpty) 'salary rate',
      if (_vacationRate.isEmpty) 'vacation rate',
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
          onPressed: missing.isEmpty && flights != null
              ? () => _calculateEarnings(flights)
              : null,
        ),
      ],
    );
  }

  Widget _workingHours(List<UserFlightsRecord>? flights) {
    return CleroCard(
      rows: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buttonRow([
                for (final type in WorkingHoursType.values)
                  _TypeButton(
                    key: _typeKeys[type],
                    text: type.label,
                    icon: type.icon,
                    isSelected: type == _model.workingHoursType,
                    onTap: () => _selectType(type),
                  ),
              ]),
              const SizedBox(height: 12.0),
              _input(),
              if (flights == null)
                const CleroLoading()
              else if (flights.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                  child: Text(
                    'Nothing added yet. ${_model.workingHoursType.emptyText}',
                    textAlign: TextAlign.center,
                    style: CleroText.caption,
                  ),
                )
              else
                _schedule(flights.byDateAdded),
            ],
          ),
        ),
      ],
    );
  }

  void _selectType(WorkingHoursType type) {
    safeSetState(() => _model.workingHoursType = type);
    // Shows all of the selected type in the row that scrolls sideways.
    final button = _typeKeys[type]!.currentContext;
    final row = button == null ? null : Scrollable.maybeOf(button);
    if (row != null && row.position.axis == Axis.horizontal) {
      row.position.ensureVisible(
        button!.findRenderObject()!,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  /// Adds entries of the selected type.
  Widget _input() {
    void cancel() => _selectType(WorkingHoursType.flights);
    return switch (_model.workingHoursType) {
      WorkingHoursType.flights => _buttonRow(
          [
            for (final airport in _airports)
              _AddButton(
                text: airport,
                onAdd: () => actions.addUserFlights(currentUserUid, airport),
              ),
          ],
          minWidth: 96.0,
        ),
      WorkingHoursType.blockHours => BlockHoursForm(onCancel: cancel),
      WorkingHoursType.groundCourse => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buttonRow(const [
              _AddButton(text: 'RGC', addedText: 'RGC added', onAdd: addRGC),
            ]),
            const SizedBox(height: 16.0),
            WorkingDaysForm(
              key: const ValueKey(WorkingHoursType.groundCourse),
              question: 'How many days was your course?',
              entryId: 'Course',
              onCancel: cancel,
            ),
          ],
        ),
      WorkingHoursType.sickDays => WorkingDaysForm(
          key: const ValueKey(WorkingHoursType.sickDays),
          question: 'How many paid days were you sick?',
          entryId: 'Sick',
          onCancel: cancel,
        ),
    };
  }

  /// Scrolls sideways on a phone. A tablet has room for all [buttons], in
  /// columns of the same width if they have a [minWidth].
  Widget _buttonRow(
    List<Widget> buttons, {
    double? minWidth,
  }) {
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

  Future<void> _calculateEarnings(List<UserFlightsRecord> flights) async {
    _model.totalFlightHours = await actions.sumFlightDurationsAsDouble(
      flights.map((e) => e.duration).toList(),
    );
    _model.salaryForBlockHours =
        _model.totalFlightHours! * double.parse(_salaryRate);
    _model.vacationPayment =
        _model.totalFlightHours! * double.parse(_vacationRate);
    _model.totalSalary = await actions.calculateTotalSalary(
      _model.salaryForBlockHours!,
      _model.vacationPayment!,
    );
    if (!mounted) {
      return;
    }

    context.openPage(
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
      extra: {'entries': flights},
    );
    safeSetState(() {});
  }
}

/// Selects a type of working hours.
class _TypeButton extends StatelessWidget {
  const _TypeButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
    required this.isSelected,
  });

  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: isSelected ? CleroColors.violet : CleroColors.violetTint,
          borderRadius: BorderRadius.circular(14.0),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48.0),
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 20.0,
                    color: isSelected ? Colors.white : CleroColors.violet,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    text,
                    // Small enough for the third type to show at the edge, so
                    // that people see that the row scrolls.
                    style: CleroText.bodyBold.copyWith(
                      fontSize: 14.0,
                      color: isSelected ? Colors.white : CleroColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Adds an entry to the schedule, such as a flight to an airport. It is violet
/// with a check mark for a moment afterwards, because the list with the new
/// entry can be out of view.
class _AddButton extends StatefulWidget {
  const _AddButton({required this.text, this.addedText, required this.onAdd});

  final String text;

  /// Instead of [text] when the entry was added.
  final String? addedText;

  /// Returns whether the entry was added.
  final Future<bool> Function() onAdd;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _isBusy = false;
  Timer? _added;

  @override
  void dispose() {
    _added?.cancel();
    super.dispose();
  }

  Future<void> _add() async {
    setState(() => _isBusy = true);
    final isAdded = await widget.onAdd();
    if (!mounted) {
      return;
    }
    setState(() {
      _isBusy = false;
      if (isAdded) {
        _added = Timer(entryAddedDuration, () => setState(() => _added = null));
      }
    });
    if (!isAdded) {
      showEntryNotAdded(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdded = _added != null;
    return Semantics(
      liveRegion: isAdded,
      label: isAdded ? 'Added' : null,
      child: Material(
        color: isAdded ? CleroColors.violet : CleroColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.0),
          side: BorderSide(
            color: isAdded ? CleroColors.violet : CleroColors.airportBorder,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A second tap in this time would add the same entry again.
          onTap: _isBusy || isAdded ? null : _add,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48.0),
            padding: const EdgeInsets.fromLTRB(11.0, 0.0, 14.0, 0.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isBusy)
                  const CleroLoader(size: 24.0)
                else
                  Icon(
                    isAdded ? Icons.check_rounded : Icons.add_rounded,
                    size: 24.0,
                    color: isAdded ? Colors.white : CleroColors.violet,
                  ),
                const SizedBox(width: 6.0),
                Text(
                  isAdded ? widget.addedText ?? widget.text : widget.text,
                  style: CleroText.bodySemiBold
                      .copyWith(color: isAdded ? Colors.white : null),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One entry of the schedule: a flight, or a number of course or sick days.
class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.entry});

  final UserFlightsRecord entry;

  @override
  Widget build(BuildContext context) {
    final isDays = entry.isDays;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: [
          if (!isDays) _value(entry.origin, 'start'),
          Expanded(
            child: isDays
                // Smaller when large text leaves no room for it.
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(entry.daysName, style: CleroText.bodyBold),
                  )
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

  Widget _value(String value, String caption, {bool atEnd = false}) => Column(
        crossAxisAlignment:
            atEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(value, style: CleroText.bodyBold),
          Text(caption, style: CleroText.smallCaption),
        ],
      );
}
