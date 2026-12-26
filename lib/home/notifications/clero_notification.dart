import '/backend/backend.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/flutter_flow_util.dart';
import '/home/aircraft_type.dart';
import '/home/deadline_reminders/calculated_deadline.dart';
import '/home/deadline_reminders/deadline_reminder.dart';
import '/home/modal_bottom_sheet_add_medical_date/modal_bottom_sheet_add_medical_date_widget.dart';
import '/home/modal_bottom_sheet_add_r_g_c/modal_bottom_sheet_add_r_g_c_widget.dart';
import '/home/modal_bottom_sheet_medical/modal_bottom_sheet_medical_widget.dart';
import '/home/modal_bottom_sheet_r_g_c/modal_bottom_sheet_r_g_c_widget.dart';
import '/home/travel_documents/travel_document.dart';
import '/home/travel_documents/travel_document_sheets.dart';
import 'package:flutter/material.dart';

/// Something the user has to act on, worked out from the dates in the app.
class CleroNotification {
  const CleroNotification({
    required this.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.due,
    required this.daysLeft,
    this.sheet,
  });

  /// Changes when the notification counts as new again.
  final String key;
  final IconData icon;
  final String title;
  final String text;

  /// The day to act by.
  final DateTime due;

  /// The days until [due], negative once it has passed.
  final int daysLeft;

  /// Opens to update the date. Shared deadlines have none.
  final Widget? sheet;

  /// Such as "in 3 days".
  String get dueText => switch (daysLeft) {
        0 => 'today',
        1 => 'tomorrow',
        -1 => 'yesterday',
        < 0 => '${-daysLeft} days ago',
        _ => 'in $daysLeft days',
      };
}

/// From this many days before it ends, Home shows a date in red. The number is
/// also in getProgressBarColor.
const _redDays = 77;

/// From this many days before, Home shows a shared deadline in red.
const _deadlineDays = 3;

/// A notification counts as new again on the days of the push reminders, see
/// firebase/scheduled-functions/reminders.js.
const _recencyReminderDays = [3];
const _documentReminderDays = [30, 3];

final _format = DateFormat('dd.MM.yyyy');

/// Everything that is red on Home or has expired, the most urgent first. Of the
/// shared [deadlines] and the calculated ones, only those the user chose.
List<CleroNotification> notificationsFor(
  UsersRecord? user,
  List<DeadlinesRecord> deadlines, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final chosen = [
    for (final deadline in deadlines)
      if (deadline.reminderOf(user, now: today) != null) deadline,
  ];
  return [
    if (user != null) ...[
      for (final aircraft in AircraftType.values)
        if (aircraft.isFlownBy(user))
          _recency(
            today,
            id: aircraft.name,
            icon: Icons.flight_land_rounded,
            title: '${aircraft.title} recency',
            required: 'Flight required.',
            date: aircraft.recentUntil(user),
            details: aircraft.detailsSheet,
            add: aircraft.addSheet,
          ),
      _recency(
        today,
        id: 'rgc',
        icon: Icons.menu_book_rounded,
        title: 'RGC',
        required: 'RGC required.',
        date: user.recencyDateRGC,
        details: const ModalBottomSheetRGCWidget(),
        add: const ModalBottomSheetAddRGCWidget(),
      ),
      _medical(today, user.medicalDeadline),
      for (final document in TravelDocument.values)
        _renewal(today, document, document.validUntil(user)),
    ],
    for (final record in chosen)
      if (record.deadline case final day?)
        _deadline(today, id: record.reference.id, name: record.title, day: day),
    for (final calculated in CalculatedDeadline.chosenBy(user, now: today))
      // It may be one of the shared deadlines.
      if (!chosen.any((record) => _isSame(record, calculated)))
        _deadline(
          today,
          id: calculated.key,
          name: calculated.name,
          day: calculated.day,
        ),
  ].nonNulls.toList()
    ..sort((a, b) => a.due.compareTo(b.due));
}

CleroNotification? _recency(
  DateTime today, {
  required String id,
  required IconData icon,
  required String title,
  required String required,
  required String date,
  required Widget details,
  required Widget add,
}) {
  final expiry = _parse(date);
  if (expiry == null) {
    return null;
  }
  final daysLeft = _daysBetween(today, expiry);
  if (daysLeft > _redDays) {
    return null;
  }
  if (daysLeft < 0) {
    return CleroNotification(
      key: '$id $date expired',
      icon: icon,
      title: '$title has expired',
      text: 'It was valid until $date.',
      due: expiry,
      daysLeft: daysLeft,
      sheet: add,
    );
  }
  final fpDate = functions.getRecencyFPDeadline(date);
  final fpDeadline = _parse(fpDate)!;
  final fpDaysLeft = _daysBetween(today, fpDeadline);
  final isFpOpen = fpDaysLeft >= 0;
  return CleroNotification(
    key: '$id $date ${_stage(fpDaysLeft, _recencyReminderDays)}',
    icon: icon,
    title: title,
    text: isFpOpen
        ? '$required Submit your FP by $fpDate. Valid until $date.'
        : '$required Valid until $date. The FP deadline was $fpDate.',
    due: isFpOpen ? fpDeadline : expiry,
    daysLeft: isFpOpen ? fpDaysLeft : daysLeft,
    sheet: details,
  );
}

CleroNotification? _medical(DateTime today, String date) {
  final expiry = _parse(date);
  if (expiry == null) {
    return null;
  }
  final daysLeft = _daysBetween(today, expiry);
  if (daysLeft > _redDays) {
    return null;
  }
  final isExpired = daysLeft < 0;
  return CleroNotification(
    key: 'medical $date '
        '${isExpired ? 'expired' : _stage(daysLeft, _documentReminderDays)}',
    icon: Icons.medical_information_rounded,
    title: isExpired ? 'Your medical has expired' : 'Renew your medical',
    text: isExpired ? 'It was valid until $date.' : 'It is valid until $date.',
    due: expiry,
    daysLeft: daysLeft,
    sheet: isExpired
        ? const ModalBottomSheetAddMedicalDateWidget()
        : const ModalBottomSheetMedicalWidget(),
  );
}

/// Counts to the day to renew the [document], not to the day it expires.
CleroNotification? _renewal(
  DateTime today,
  TravelDocument document,
  String validUntil,
) {
  final expiry = _parse(validUntil);
  if (expiry == null) {
    return null;
  }
  final name = document.nameInSentence;
  final daysToExpiry = _daysBetween(today, expiry);
  if (daysToExpiry < 0) {
    return CleroNotification(
      key: '${document.name} $validUntil expired',
      icon: Icons.badge_rounded,
      title: 'Your $name has expired',
      text: 'It was valid until $validUntil.',
      due: expiry,
      daysLeft: daysToExpiry,
      sheet: AddTravelDocumentSheet(document: document),
    );
  }
  final renewBy = TravelDocument.renewBy(validUntil);
  final due = _parse(renewBy)!;
  final daysLeft = _daysBetween(today, due);
  if (daysLeft > _redDays) {
    return null;
  }
  final rule = switch (document) {
    TravelDocument.passport => 'The renewal must be complete by $renewBy.',
    TravelDocument.visa => 'It is recommended to renew it by about $renewBy.',
  };
  return CleroNotification(
    key: '${document.name} $validUntil '
        '${_stage(daysLeft, _documentReminderDays)}',
    icon: Icons.badge_rounded,
    title: 'Renew your $name',
    text: '$rule Valid until $validUntil.',
    due: due,
    daysLeft: daysLeft,
    sheet: TravelDocumentSheet(document: document),
  );
}

bool _isSame(DeadlinesRecord record, CalculatedDeadline calculated) =>
    CalculatedDeadline.nameKeyOf(record.title) ==
        CalculatedDeadline.nameKeyOf(calculated.name) &&
    record.deadline != null &&
    _daysBetween(record.deadline!, calculated.day) == 0;

CleroNotification? _deadline(
  DateTime today, {
  required String id,
  required String name,
  required DateTime day,
}) {
  final daysLeft = _daysBetween(today, day);
  if (daysLeft < 0 || daysLeft > _deadlineDays) {
    return null;
  }
  return CleroNotification(
    key: '$id ${_format.format(day)}',
    icon: Icons.event_rounded,
    title: name,
    text: 'The last day is ${DateFormat('EEEE, d MMMM').format(day)}.',
    due: DateTime(day.year, day.month, day.day),
    daysLeft: daysLeft,
  );
}

/// How many of the [reminderDays] have come.
int _stage(int daysLeft, List<int> reminderDays) =>
    reminderDays.where((days) => daysLeft <= days).length;

/// Counts calendar days. In UTC every day has 24 hours.
int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

DateTime? _parse(String date) {
  try {
    return _format.parseStrict(date);
  } on FormatException {
    return null;
  }
}
