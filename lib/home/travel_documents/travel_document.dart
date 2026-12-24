import '/backend/backend.dart';

/// A document whose expiry date the user keeps in the app.
enum TravelDocument {
  passport('Passport', 'passport'),
  visa('US Visa', 'US visa');

  const TravelDocument(this.title, this.nameInSentence);

  final String title;
  final String nameInSentence;

  /// The expiry date as dd.MM.yyyy, or empty if there is none.
  String validUntil(UsersRecord? user) =>
      switch (this) {
        passport => user?.passportDeadline,
        visa => user?.visaDeadline,
      } ??
      '';

  /// The change to the user's profile that saves [date], as dd.MM.yyyy.
  Map<String, dynamic> toUserData(String date) => switch (this) {
        passport => createUsersRecordData(passportDeadline: date),
        visa => createUsersRecordData(visaDeadline: date),
      };
}
