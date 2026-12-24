import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// A document whose expiry date the user keeps in the app.
enum TravelDocument {
  passport(
    'Passport',
    'passport',
    'Some destinations may deny entry if your passport is close to expiring. '
        'It is mandatory to complete the renewal at least $renewalDays days '
        'before the expiry date.',
  ),
  visa(
    'US Visa',
    'US visa',
    'It is recommended to update the US visa approximately $renewalDays days '
        'before the expiry date.',
  );

  const TravelDocument(this.title, this.nameInSentence, this.renewalRule);

  final String title;
  final String nameInSentence;

  /// Explains when to renew the document.
  final String renewalRule;

  /// How many days before it expires a document has to be renewed. The
  /// reminders use the same number, in
  /// firebase/scheduled-functions/reminders.js.
  static const renewalDays = 180;

  /// The expiry date as dd.MM.yyyy, or empty if there is none.
  String validUntil(UsersRecord? user) =>
      switch (this) {
        passport => user?.passportDeadline,
        visa => user?.visaDeadline,
      } ??
      '';

  /// The day to renew a document that is [validUntil], as dd.MM.yyyy.
  /// Empty if that is not a date.
  static String renewBy(String validUntil) {
    final expiry = _parse(validUntil);
    return expiry == null
        ? ''
        : _format.format(
            DateTime(expiry.year, expiry.month, expiry.day - renewalDays),
          );
  }

  /// Such as "in 876 days" for a document that is [validUntil]. Empty if that
  /// is not a date.
  static String expiresIn(String validUntil, {DateTime? now}) {
    final expiry = _parse(validUntil);
    if (expiry == null) {
      return '';
    }
    final today = now ?? DateTime.now();
    // In UTC every day has 24 hours.
    final days = DateTime.utc(expiry.year, expiry.month, expiry.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    return switch (days) {
      0 => 'today',
      1 => 'in 1 day',
      _ => 'in $days days',
    };
  }

  static DateFormat get _format => DateFormat('dd.MM.yyyy');

  static DateTime? _parse(String date) {
    try {
      return _format.parseStrict(date);
    } on FormatException {
      return null;
    }
  }

  /// The change to the user's profile that saves [date], as dd.MM.yyyy.
  Map<String, dynamic> toUserData(String date) => switch (this) {
        passport => createUsersRecordData(passportDeadline: date),
        visa => createUsersRecordData(visaDeadline: date),
      };
}
