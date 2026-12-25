import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// The choice of the user to be notified before a shared deadline.
extension DeadlineReminder on DeadlinesRecord {
  /// The name without the tabs that some entries start with.
  String get title => name.trim();

  bool isChosenBy(UsersRecord? user) =>
      user?.notifyDeadlines.contains(reference.id) ?? false;

  /// Such as "Sunday, 3 January", or null once the day has passed.
  String? lastDay({DateTime? now}) {
    final day = deadline;
    final today = now ?? DateTime.now();
    return day == null ||
            day.isBefore(DateTime(today.year, today.month, today.day))
        ? null
        : DateFormat('EEEE, d MMMM').format(day);
  }

  /// Saves the choice. It stays until the user changes it, also when the
  /// deadline moves on to the next month.
  Future<void> choose(bool isChosen) => currentUserReference!.update({
        'notifyDeadlines': isChosen
            ? FieldValue.arrayUnion([reference.id])
            : FieldValue.arrayRemove([reference.id]),
      });
}
