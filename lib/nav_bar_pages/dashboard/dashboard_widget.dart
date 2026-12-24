import '';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_card.dart';
import '/components/clero_expiry_row.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/modal_bottom_sheet_add_aircraft_type/modal_bottom_sheet_add_aircraft_type_widget.dart';
import '/home/modal_bottom_sheet_add_medical_date/modal_bottom_sheet_add_medical_date_widget.dart';
import '/home/modal_bottom_sheet_add_r_g_c/modal_bottom_sheet_add_r_g_c_widget.dart';
import '/home/modal_bottom_sheet_add_recency_a220/modal_bottom_sheet_add_recency_a220_widget.dart';
import '/home/modal_bottom_sheet_add_recency_a320/modal_bottom_sheet_add_recency_a320_widget.dart';
import '/home/modal_bottom_sheet_add_recency_a330340/modal_bottom_sheet_add_recency_a330340_widget.dart';
import '/home/modal_bottom_sheet_add_recency_boeing/modal_bottom_sheet_add_recency_boeing_widget.dart';
import '/home/modal_bottom_sheet_aircraft_type/modal_bottom_sheet_aircraft_type_widget.dart';
import '/home/modal_bottom_sheet_medical/modal_bottom_sheet_medical_widget.dart';
import '/home/modal_bottom_sheet_r_g_c/modal_bottom_sheet_r_g_c_widget.dart';
import '/home/modal_bottom_sheet_recency_a220/modal_bottom_sheet_recency_a220_widget.dart';
import '/home/modal_bottom_sheet_recency_a320/modal_bottom_sheet_recency_a320_widget.dart';
import '/home/modal_bottom_sheet_recency_a330340/modal_bottom_sheet_recency_a330340_widget.dart';
import '/home/modal_bottom_sheet_recency_boeing/modal_bottom_sheet_recency_boeing_widget.dart';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/login_signup/verify_email_reminder/verify_email_reminder_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'dashboard_model.dart';
export 'dashboard_model.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({
    super.key,
    this.landingA220,
  });

  final String? landingA220;

  static String routeName = 'Dashboard';
  static String routePath = '/dashboard';

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  late DashboardModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final _deadlinesStream = queryDeadlinesRecord(
    queryBuilder: (deadlinesRecord) => deadlinesRecord
        .where('deadline', isGreaterThan: getCurrentTimestamp)
        .orderBy('deadline'),
    limit: 4,
  );
  final _eventsStream = queryEventsRecord(
    queryBuilder: (eventsRecord) => eventsRecord.orderBy('date'),
    limit: 2,
  );

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DashboardModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      _model.calculatedRecency = await actions.calculateRecency();
      _model.recencyA220 = _model.calculatedRecency!.firstOrNull!;
      _model.recencyA320 = (_model.calculatedRecency!.elementAtOrNull(1))!;
      _model.recencyA330340 = (_model.calculatedRecency!.elementAtOrNull(2))!;
      _model.recencyBoeing = _model.calculatedRecency!.lastOrNull!;
      safeSetState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  /// Opens [sheet] from the bottom. It covers [heightFactor] of the screen.
  Future<void> _openSheet(Widget sheet, double heightFactor) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Color(0x59000000),
      enableDrag: false,
      context: context,
      builder: (context) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Padding(
            padding: MediaQuery.viewInsetsOf(context),
            child: Container(
              height: MediaQuery.sizeOf(context).height * heightFactor,
              child: sheet,
            ),
          ),
        );
      },
    );
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return CleroTabPage(
      scaffoldKey: scaffoldKey,
      tab: CleroTab.home,
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VerifyEmailReminderWidget(),
            AuthUserStreamWidget(builder: (context) => _aircraftRecency()),
          ],
        ),
        CleroSection(
          title: 'Recurrent Training',
          child: AuthUserStreamWidget(
            builder: (context) => CleroCard(rows: [_rgcRow()]),
          ),
        ),
        CleroSection(
          title: 'Medical',
          child: AuthUserStreamWidget(
            builder: (context) => CleroCard(rows: [_medicalRow()]),
          ),
        ),
        CleroSection(title: 'Deadlines', child: _deadlines()),
        CleroSection(title: 'Next events', child: _events()),
      ],
    );
  }

  Widget _aircraftRecency() {
    final user = currentUserDocument;
    final a220 = valueOrDefault(user?.recencyDateA220, '');
    final a320 = valueOrDefault(user?.recencyDateA320, '');
    final a330340 = valueOrDefault(user?.recencyDateA330340, '');
    final boeing = valueOrDefault(user?.recencyDateBeoing, '');
    final rows = [
      if (valueOrDefault<bool>(user?.atA220, false))
        _aircraftRow(
          'Airbus 220',
          a220,
          isRecent: functions.isRecencyDateInFutureA220(a220),
          details: ModalBottomSheetRecencyA220Widget(),
          add: ModalBottomSheetAddRecencyA220Widget(),
        ),
      if (valueOrDefault<bool>(user?.atA320, false))
        _aircraftRow(
          'Airbus 320',
          a320,
          isRecent: functions.isRecencyDateInFutureA320(a320),
          details: ModalBottomSheetRecencyA320Widget(),
          add: ModalBottomSheetAddRecencyA320Widget(),
        ),
      if (valueOrDefault<bool>(user?.atA330340, false))
        _aircraftRow(
          'Airbus 330/340',
          a330340,
          isRecent: functions.isRecencyDateInFutureA330340(a330340),
          details: ModalBottomSheetRecencyA330340Widget(),
          add: ModalBottomSheetAddRecencyA330340Widget(),
        ),
      if (valueOrDefault<bool>(user?.aTBeoing, false))
        _aircraftRow(
          'Boeing 777',
          boeing,
          isRecent: functions.isRecencyDateInFutureBeoing(boeing),
          details: ModalBottomSheetRecencyBoeingWidget(),
          add: ModalBottomSheetAddRecencyBoeingWidget(),
        ),
    ];

    return CleroCard.violet(
      rows: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Aircraft Recency',
                  style: CleroText.cardTitle.copyWith(color: Colors.white),
                ),
              ),
              CleroIconButton(
                icon: Icons.info_outline_rounded,
                label: 'About aircraft recency',
                color: CleroColors.violet,
                fill: Colors.white,
                onPressed: () => _openSheet(
                  ModalBottomSheetAircraftTypeWidget(
                    requestTypeOutput: '',
                    selectedDateOutput: '',
                    daysRemainingOutput: '',
                    submissionOpenOutput: false,
                    submissionOpensInOutput: '',
                    calculatedDeadlineOutput: '',
                    showWarningTextRadioOutput: false,
                    showWarningTextDateOutput: false,
                  ),
                  0.45,
                ),
              ),
            ],
          ),
        ),
        if (rows.isEmpty)
          CleroAddRow(
            title: 'Add Aircraft Types',
            onViolet: true,
            onTap: () =>
                _openSheet(ModalBottomSheetAddAircraftTypeWidget(), 0.65),
          ),
        ...rows,
      ],
    );
  }

  Widget _aircraftRow(
    String name,
    String date, {
    required bool isRecent,
    required Widget details,
    required Widget add,
  }) =>
      isRecent
          ? CleroExpiryRow(
              title: name,
              caption: 'Recent until',
              date: date,
              onViolet: true,
              onTap: () => _openSheet(details, 0.65),
            )
          : CleroAddRow(
              title: name,
              caption: 'Add your last flight',
              onViolet: true,
              onTap: () => _openSheet(add, 0.65),
            );

  Widget _rgcRow() {
    final date = valueOrDefault(currentUserDocument?.recencyDateRGC, '');
    if (functions.isRecencyDateInFutureRGC(date)) {
      return CleroExpiryRow(
        title: 'RGC',
        caption: 'Valid until',
        date: date,
        onTap: () => _openSheet(ModalBottomSheetRGCWidget(), 0.7),
      );
    }
    return CleroAddRow(
      title: date == '' ? 'Add RGC' : 'RGC',
      caption: date == '' ? null : 'Add your last RGC',
      onTap: () => _openSheet(ModalBottomSheetAddRGCWidget(), 0.65),
    );
  }

  Widget _medicalRow() {
    final deadline = valueOrDefault(currentUserDocument?.medicalDeadline, '');
    final hasDate = valueOrDefault(currentUserDocument?.medicalDate, '') != '';
    if (functions.isMedicalDeadlineInFuture(deadline)) {
      return CleroExpiryRow(
        title: 'Medical',
        caption: 'Valid until',
        date: deadline,
        onTap: () => _openSheet(ModalBottomSheetMedicalWidget(), 0.55),
      );
    }
    return CleroAddRow(
      title: hasDate ? 'Medical' : 'Add Medical',
      caption: hasDate ? 'Add your last Medical' : null,
      onTap: () => _openSheet(ModalBottomSheetAddMedicalDateWidget(), 0.5),
    );
  }

  Widget _deadlines() => StreamBuilder<List<DeadlinesRecord>>(
        stream: _deadlinesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return _loading();
          }
          return CleroCard(
            rows: [
              for (final record in snapshot.data!)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      _networkIcon(record.iconImage),
                      const SizedBox(width: 12.0),
                      Expanded(child: Text(record.name, style: CleroText.body)),
                      const SizedBox(width: 12.0),
                      Text(
                        dateTimeFormat("MMMEd", record.deadline!),
                        style: CleroText.bodyBold,
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: 12.0,
                        height: 12.0,
                        decoration: BoxDecoration(
                          color: functions.getDeadlineColor(
                              dateTimeFormat("d/M/y", record.deadline!)),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );

  Widget _events() => StreamBuilder<List<EventsRecord>>(
        stream: _eventsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return _loading();
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, record) in snapshot.data!.indexed) ...[
                    if (index > 0) const SizedBox(width: 10.0),
                    Container(
                      width: 175.0,
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: CleroColors.surface,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dateTimeFormat("MMMEd", record.date!),
                                  style: CleroText.bodyBold,
                                ),
                              ),
                              _networkIcon(record.iconImage),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Text(record.name, style: CleroText.caption),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );

  Widget _loading() => const SizedBox(
        height: 110.0,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(CleroColors.violet),
          ),
        ),
      );

  Widget _networkIcon(String url) => Container(
        width: 40.0,
        height: 40.0,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CleroColors.violetTint,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Image.network(url, width: 24.0, height: 24.0, fit: BoxFit.cover),
      );
}
