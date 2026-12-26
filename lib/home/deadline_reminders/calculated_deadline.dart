import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// The deadline of a request, worked out by the deadline calculator. The user
/// can choose to be notified before it. Their choices are saved in their
/// profile, see [UsersRecord.calculatedDeadlines].
class CalculatedDeadline {
  const CalculatedDeadline({required this.name, required this.day});

  /// Null unless [day] is a date as dd.MM.yyyy.
  static CalculatedDeadline? tryParse({
    required String name,
    required String day,
  }) {
    try {
      return CalculatedDeadline(name: name, day: _format.parseStrict(day));
    } on FormatException {
      return null;
    }
  }

  /// Those the user chose that are not over yet, the next one first.
  static List<CalculatedDeadline> chosenBy(
    UsersRecord? user, {
    DateTime? now,
  }) =>
      [
        for (final deadline in _saved(user))
          if (deadline.daysLeft(now: now) >= 0) deadline,
      ]..sort((a, b) => a.day.compareTo(b.day));

  static Iterable<CalculatedDeadline> _saved(UsersRecord? user) sync* {
    for (final entry in [...?user?.calculatedDeadlines.values]) {
      if (entry case {'name': final String name, 'day': final String day}) {
        final deadline = tryParse(name: name, day: day);
        if (deadline != null) {
          yield deadline;
        }
      }
    }
  }

  static DateFormat get _format => DateFormat('dd.MM.yyyy');

  /// Such as "Flight Request".
  final String name;
  final DateTime day;

  /// The same request type and day are the same deadline.
  String get key =>
      '${nameKeyOf(name)}-${DateFormat('yyyy-MM-dd').format(day)}';

  /// The same for "Short-term Freeday" and "Short-term free day". The function
  /// that sends the reminders has the same rule, in
  /// firebase/scheduled-functions/reminders.js.
  static String nameKeyOf(String name) =>
      name.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  /// In UTC every day has 24 hours.
  int daysLeft({DateTime? now}) {
    final today = now ?? DateTime.now();
    return DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
  }

  /// Whether the message, sent 3 days before at 9:00, has already gone out.
  bool isTooLateToSend({DateTime? now}) {
    final left = daysLeft(now: now);
    return left < 3 || left == 3 && (now ?? DateTime.now()).hour >= 9;
  }

  bool isChosenBy(UsersRecord? user) =>
      user?.calculatedDeadlines.containsKey(key) ?? false;

  /// Saves the choice, and forgets the deadlines that are over.
  Future<void> setReminder(bool isOn) => currentUserReference!.update({
        for (final deadline in _saved(currentUserDocument))
          if (deadline.daysLeft() < 0)
            'calculatedDeadlines.${deadline.key}': FieldValue.delete(),
        'calculatedDeadlines.$key': isOn
            ? {'name': name, 'day': _format.format(day)}
            : FieldValue.delete(),
      });
}
