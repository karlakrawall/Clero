import '';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_radio_row.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'deadline_calculator_model.dart';
export 'deadline_calculator_model.dart';

class DeadlineCalculatorWidget extends StatefulWidget {
  const DeadlineCalculatorWidget({super.key});

  static String routeName = 'DeadlineCalculator';
  static String routePath = '/deadlineCalculator';

  @override
  State<DeadlineCalculatorWidget> createState() =>
      _DeadlineCalculatorWidgetState();
}

class _DeadlineCalculatorWidgetState extends State<DeadlineCalculatorWidget> {
  late DeadlineCalculatorModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DeadlineCalculatorModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasNoType = !_model.requestTypeFR &&
        !_model.requestTypeSTF &&
        !_model.requestTypeLTF;
    final hasNoDate = _model.selectedDate == '' || _model.selectedDate == '""';

    return CleroTabPage(
      scaffoldKey: scaffoldKey,
      tab: CleroTab.deadlines,
      sections: [
        CleroSection(
          title: '1. Request Type',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleroCard(
                rows: [
                  CleroRadioRow(
                    title: 'Flight Request',
                    isSelected: _model.requestTypeFR,
                    onTap: () => _selectType(flightRequest: true),
                  ),
                  CleroRadioRow(
                    title: 'Short-term Freeday',
                    isSelected: _model.requestTypeSTF,
                    onTap: () => _selectType(shortTermFreeday: true),
                  ),
                  CleroRadioRow(
                    title: 'Long-term Freeday',
                    isSelected: _model.requestTypeLTF,
                    onTap: () => _selectType(longTermFreeday: true),
                  ),
                ],
              ),
              if (_model.showWarningTextRadio && hasNoType)
                _warning('Please select a request type'),
            ],
          ),
        ),
        CleroSection(
          title: '2. Start Date',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleroCard(rows: [_startDate()]),
              if (_model.showWarningTextDate && hasNoDate)
                _warning('Please choose a date '),
            ],
          ),
        ),
      ],
      button: CleroButton(
        text: 'Calculate Deadline',
        onPressed: _calculateDeadline,
      ),
    );
  }

  void _selectType({
    bool flightRequest = false,
    bool shortTermFreeday = false,
    bool longTermFreeday = false,
  }) {
    _model.requestTypeFR = flightRequest;
    _model.requestTypeSTF = shortTermFreeday;
    _model.requestTypeLTF = longTermFreeday;
    _model.showWarningTextRadio = false;
    safeSetState(() {});
  }

  Widget _warning(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4.0, 8.0, 4.0, 0.0),
        child: Text(
          text,
          style: CleroText.caption.copyWith(color: CleroColors.danger),
        ),
      );

  Widget _startDate() => Container(
        constraints: const BoxConstraints(minHeight: 64.0),
        padding: const EdgeInsets.fromLTRB(16.0, 10.0, 10.0, 10.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                dateTimeFormat("d/M/y", _model.datePicked),
                style: CleroText.body,
              ),
            ),
            Semantics(
              button: true,
              label: 'Open calendar',
              child: Material(
                color: CleroColors.violetTint,
                borderRadius: BorderRadius.circular(12.0),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _pickDate,
                  child: SizedBox(
                    width: 44.0,
                    height: 44.0,
                    child: Center(
                      child: Container(
                        width: 24.0,
                        height: 24.0,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image:
                                AssetImage('assets/images/calendar_month.png'),
                            colorFilter: ColorFilter.mode(
                                CleroColors.violet, BlendMode.srcIn),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: getCurrentTimestamp,
      firstDate: getCurrentTimestamp,
      lastDate: DateTime(2050),
      builder: (context, child) => wrapInMaterialDatePickerTheme(
        context,
        child!,
        headerBackgroundColor: CleroColors.nightViolet,
        headerForegroundColor: Colors.white,
        headerTextStyle: CleroText.pageTitle,
        pickerBackgroundColor: CleroColors.surface,
        pickerForegroundColor: CleroColors.ink,
        selectedDateTimeBackgroundColor: CleroColors.violet,
        selectedDateTimeForegroundColor: Colors.white,
        actionButtonForegroundColor: CleroColors.violet,
        iconSize: 24.0,
      ),
    );
    // Cancelled: keep the date chosen before.
    if (picked == null) {
      return;
    }
    safeSetState(() {
      _model.datePicked = DateTime(picked.year, picked.month, picked.day);
      _model.selectedDate = dateTimeFormat("d/M/y", _model.datePicked);
      _model.showWarningTextDate = false;
    });
  }

  Future<void> _calculateDeadline() async {
    var _shouldSetState = false;
    _model.selectedDate = dateTimeFormat("d/M/y", _model.datePicked);
    _model.showWarningTextRadio = true;
    _model.showWarningTextDate = true;
    safeSetState(() {});
    if ((_model.selectedDate != '') || (_model.selectedDate != '')) {
      if (_model.requestTypeFR ||
          _model.requestTypeSTF ||
          _model.requestTypeLTF) {
        _model.outputCalculation = await actions.calculateRequestDeadline(
          _model.selectedDate,
          _model.requestTypeFR,
          _model.requestTypeSTF,
          _model.requestTypeLTF,
        );
        _shouldSetState = true;
      } else {
        if (_shouldSetState) safeSetState(() {});
        return;
      }

      _model.calculatedDeadline = _model.outputCalculation!.firstOrNull!;
      _model.daysRemaining = (_model.outputCalculation!.elementAtOrNull(1))!;
      _model.submissionOpensIn =
          (_model.outputCalculation!.elementAtOrNull(3))!;
      _model.showWarningTextRadio = false;
      _model.showWarningTextDate = false;
      _model.submissionOpen = (_model.outputCalculation!.elementAtOrNull(2))!;
      safeSetState(() {});

      context.pushNamed(
        ResultWidget.routeName,
        queryParameters: {
          'requestDeadline': serializeParam(
            _model.outputCalculation?.firstOrNull,
            ParamType.String,
          ),
          'daysRemaining': serializeParam(
            _model.outputCalculation?.elementAtOrNull(1),
            ParamType.String,
          ),
          'selectedDate': serializeParam(
            _model.selectedDate,
            ParamType.String,
          ),
          'submissionOpensIn': serializeParam(
            _model.outputCalculation?.elementAtOrNull(3),
            ParamType.String,
          ),
          'requestTypeFR': serializeParam(
            _model.requestTypeFR,
            ParamType.bool,
          ),
          'requestTypeSTF': serializeParam(
            _model.requestTypeSTF,
            ParamType.bool,
          ),
          'requestTypeLTF': serializeParam(
            _model.requestTypeLTF,
            ParamType.bool,
          ),
          'submissionOpen': serializeParam(
            _model.outputCalculation?.elementAtOrNull(2),
            ParamType.String,
          ),
        }.withoutNulls,
        extra: <String, dynamic>{
          kTransitionInfoKey: TransitionInfo(
            hasTransition: true,
            transitionType: PageTransitionType.fade,
            duration: Duration(milliseconds: 0),
          ),
        },
      );
    } else {
      if (_shouldSetState) safeSetState(() {});
      return;
    }

    if (_shouldSetState) safeSetState(() {});
  }
}
