import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// How often the user gets notified before a shared deadline.
enum ReminderMode {
  /// Only before the date that the deadline has now.
  once('Once'),

  /// Until the user switches it off.
  monthly('Every month');

  const ReminderMode(this.title);

  final String title;
}

/// The choice of the user to be notified before a shared deadline. It is saved
/// in their profile, see [UsersRecord.notifyDeadlines].
extension DeadlineReminder on DeadlinesRecord {
  /// The name without the tabs that some entries start with.
  String get title => name.trim();

  /// Null if the user does not get notified.
  ReminderMode? reminderOf(UsersRecord? user, {DateTime? now}) {
    final choice = user?.notifyDeadlines[reference.id];
    if (choice == 'monthly') {
      return ReminderMode.monthly;
    }
    return choice is DateTime && _isSameDate(choice) && !_isPast(now)
        ? ReminderMode.once
        : null;
  }

  /// Whether [date] is still the date of this deadline. It may be corrected by
  /// some days, but not move on to the next month. The function that sends the
  /// reminders has the same rule, in firebase/scheduled-functions/reminders.js.
  bool _isSameDate(DateTime date) =>
      deadline != null && deadline!.difference(date).inDays.abs() < 15;

  bool _isPast(DateTime? now) => _daysLeft(now) < 0;

  /// In UTC every day has 24 hours.
  int _daysLeft(DateTime? now) {
    final day = deadline;
    if (day == null) {
      return -1;
    }
    final today = now ?? DateTime.now();
    return DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
  }

  /// Whether the message for the current date, sent 3 days before at 9:00, has
  /// already gone out.
  bool isTooLateToSend({DateTime? now}) {
    final daysLeft = _daysLeft(now);
    return daysLeft < 3 || daysLeft == 3 && (now ?? DateTime.now()).hour >= 9;
  }

  /// Such as "Sunday, 3 January", or null once the day has passed.
  String? lastDay({DateTime? now}) =>
      _isPast(now) ? null : DateFormat('EEEE, d MMMM').format(deadline!);

  /// Saves the choice. Null switches the reminder off.
  Future<void> setReminder(ReminderMode? mode) => currentUserReference!.update({
        'notifyDeadlines.${reference.id}': switch (mode) {
          ReminderMode.once => Timestamp.fromDate(deadline!),
          ReminderMode.monthly => 'monthly',
          null => FieldValue.delete(),
        },
      });
}
