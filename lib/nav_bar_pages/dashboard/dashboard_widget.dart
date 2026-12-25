import '/components/clero_loading.dart';
import '';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications.dart';
import '/components/clero_card.dart';
import '/components/clero_columns.dart';
import '/components/clero_expiry_row.dart';
import '/components/clero_icon_button.dart';
import '/components/clero_nav_bar.dart';
import '/components/clero_sheet.dart';
import '/components/clero_tab_page.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/home/aircraft_type.dart';
import '/home/modal_bottom_sheet_add_aircraft_type/modal_bottom_sheet_add_aircraft_type_widget.dart';
import '/home/modal_bottom_sheet_add_medical_date/modal_bottom_sheet_add_medical_date_widget.dart';
import '/home/modal_bottom_sheet_add_r_g_c/modal_bottom_sheet_add_r_g_c_widget.dart';
import '/home/modal_bottom_sheet_aircraft_type/modal_bottom_sheet_aircraft_type_widget.dart';
import '/home/modal_bottom_sheet_medical/modal_bottom_sheet_medical_widget.dart';
import '/home/modal_bottom_sheet_r_g_c/modal_bottom_sheet_r_g_c_widget.dart';
import '/home/notifications/notification_bell.dart';
import '/home/notifications/notifications_drawer.dart';
import '/home/deadline_reminders/deadline_reminder.dart';
import '/home/deadline_reminders/deadline_sheet.dart';
import '/home/travel_documents/travel_document.dart';
import '/home/travel_documents/travel_document_sheets.dart';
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

  // They keep their data when a tablet turns and they move on the page.
  final _deadlinesKey = GlobalKey();
  final _eventsKey = GlobalKey();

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

  Future<void> _openSheet(Widget sheet) async {
    await showCleroSheet(context, sheet);
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rgc = CleroSection(
      title: 'Recurrent Training',
      child: AuthUserStreamWidget(
        builder: (context) => CleroCard(rows: [_rgcRow()]),
      ),
    );
    final medical = CleroSection(
      title: 'Medical',
      child: AuthUserStreamWidget(
        builder: (context) => CleroCard(rows: [_medicalRow()]),
      ),
    );
    final travelDocuments = CleroSection(
      title: 'Travel Documents',
      child: AuthUserStreamWidget(
        builder: (context) => CleroCard(
          rows: [
            for (final document in TravelDocument.values)
              _travelDocumentRow(document),
          ],
        ),
      ),
    );
    final deadlines = CleroSection(
      key: _deadlinesKey,
      title: 'Deadlines',
      child: _deadlines(),
    );
    final events = CleroSection(
      key: _eventsKey,
      title: 'Next events',
      child: _events(),
    );
    final hasGrid = hasRoomForColumns(context);

    return CleroTabPage(
      scaffoldKey: scaffoldKey,
      tab: CleroTab.home,
      headerAction: const NotificationBell(),
      sideDrawer: isTabletSize(context) ? const NotificationsDrawer() : null,
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const VerifyEmailReminderWidget(),
          AuthUserStreamWidget(builder: (context) => _aircraftRecency()),
        ],
      ),
      sections: hasGrid
          ? [deadlines, travelDocuments]
          : [rgc, medical, travelDocuments],
      sideSections: hasGrid ? [events, rgc, medical] : [deadlines, events],
    );
  }

  Widget _aircraftRecency() {
    final user = currentUserDocument;
    final rows = [
      if (user != null)
        for (final aircraft in AircraftType.values)
          if (aircraft.isFlownBy(user))
            _aircraftRow(aircraft, aircraft.recentUntil(user)),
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
                color: Colors.white,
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
                ),
              ),
            ],
          ),
        ),
        if (rows.isEmpty)
          CleroAddRow(
            title: 'Add Aircraft Types',
            onViolet: true,
            onTap: () => _openSheet(ModalBottomSheetAddAircraftTypeWidget()),
          ),
        // A tablet on its side has room for the aircraft side by side.
        if (rows.length > 1 && hasRoomForColumns(context, from: 1000.0))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final row in rows) Expanded(child: row)],
          )
        else
          ...rows,
      ],
    );
  }

  Widget _aircraftRow(AircraftType aircraft, String date) =>
      functions.isRecencyDateInFutureRGC(date)
          ? CleroExpiryRow(
              title: aircraft.title,
              caption: 'Recent until',
              date: date,
              onViolet: true,
              onTap: () => _openSheet(aircraft.detailsSheet),
            )
          : CleroAddRow(
              title: aircraft.title,
              caption: 'Add your last flight',
              onViolet: true,
              onTap: () => _openSheet(aircraft.addSheet),
            );

  Widget _rgcRow() {
    final date = valueOrDefault(currentUserDocument?.recencyDateRGC, '');
    if (functions.isRecencyDateInFutureRGC(date)) {
      return CleroExpiryRow(
        title: 'RGC',
        caption: 'Valid until',
        date: date,
        onTap: () => _openSheet(ModalBottomSheetRGCWidget()),
      );
    }
    return CleroAddRow(
      title: date == '' ? 'Add RGC' : 'RGC',
      caption: date == '' ? null : 'Add your last RGC',
      onTap: () => _openSheet(ModalBottomSheetAddRGCWidget()),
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
        onTap: () => _openSheet(ModalBottomSheetMedicalWidget()),
      );
    }
    return CleroAddRow(
      title: hasDate ? 'Medical' : 'Add Medical',
      caption: hasDate ? 'Add your last Medical' : null,
      onTap: () => _openSheet(ModalBottomSheetAddMedicalDateWidget()),
    );
  }

  Widget _travelDocumentRow(TravelDocument document) {
    final validUntil = document.validUntil(currentUserDocument);
    // Works for any expiry date, not only the medical.
    if (functions.isMedicalDeadlineInFuture(validUntil)) {
      return CleroExpiryRow(
        title: document.title,
        caption: 'Renew by',
        date: TravelDocument.renewBy(validUntil),
        onTap: () => _openSheet(TravelDocumentSheet(document: document)),
      );
    }
    return CleroAddRow(
      title: validUntil == '' ? 'Add ${document.title}' : document.title,
      caption: validUntil == '' ? null : 'Add your new ${document.title}',
      onTap: () => _openSheet(AddTravelDocumentSheet(document: document)),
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
                InkWell(
                  onTap: () => _openSheet(
                    DeadlineSheet(deadline: record, push: pushNotifications),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        _networkIcon(record.iconImage),
                        const SizedBox(width: 12.0),
                        // The date moves below the name when large text
                        // leaves no room.
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12.0,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(record.title, style: CleroText.body),
                                  AuthUserStreamWidget(
                                    builder: (context) => _reminderState(
                                      record.isChosenBy(currentUserDocument),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                dateTimeFormat("MMMEd", record.deadline!),
                                style: CleroText.bodyBold,
                              ),
                            ],
                          ),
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
                ),
            ],
          );
        },
      );

  /// Shows whether the user gets notified about a deadline.
  Widget _reminderState(bool isChosen) {
    final color = isChosen ? CleroColors.violet : CleroColors.slate;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isChosen
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
          size: 16.0,
          color: color,
        ),
        const SizedBox(width: 4.0),
        Flexible(
          child: Text(
            isChosen ? 'Reminder on' : 'Get notified',
            style: CleroText.smallCaption.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  Widget _events() => StreamBuilder<List<EventsRecord>>(
        stream: _eventsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return _loading();
          }
          if (isTabletSize(context)) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, record) in snapshot.data!.indexed) ...[
                    if (index > 0) const SizedBox(width: 10.0),
                    Expanded(child: _event(record)),
                  ],
                ],
              ),
            );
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
                    SizedBox(width: 175.0, child: _event(record)),
                  ],
                ],
              ),
            ),
          );
        },
      );

  Widget _event(EventsRecord record) => Container(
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
      );

  Widget _loading() => const SizedBox(
        height: 110.0,
        child: CleroLoading(),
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
