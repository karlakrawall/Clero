import 'package:clero/backend/backend.dart';
import 'package:clero/flutter_flow/custom_functions.dart';
import 'package:clero/home/travel_documents/travel_document.dart';
import 'package:clero/home/travel_documents/travel_document_sheets.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fake_firebase.dart';

String daysFromNow(int days) =>
    DateFormat('dd.MM.yyyy').format(DateTime.now().add(Duration(days: days)));

void main() {
  setUpAll(() => setUpFakeFirebase(FakeAuth()));
  tearDown(() => currentUserDocument = null);

  test('each document is saved in its own field and read back', () {
    for (final (document, field) in [
      (TravelDocument.passport, 'passportDeadline'),
      (TravelDocument.visa, 'visaDeadline'),
    ]) {
      final data = document.toUserData('24.03.2030');
      expect(data, {field: '24.03.2030'});
      final user = UsersRecord.getDocumentFromData(
        data,
        UsersRecord.collection.doc('user-1'),
      );
      expect(document.validUntil(user), '24.03.2030');
      expect(document.validUntil(null), '');
    }
  });

  test('a document is renewed 180 days before it expires', () {
    expect(TravelDocument.renewBy('19.05.2029'), '20.11.2028');
    expect(TravelDocument.renewBy(''), '');
  });

  test('the days until the expiry are counted', () {
    final now = DateTime(2026, 12, 24, 17, 30);
    expect(TravelDocument.expiresIn('19.05.2029', now: now), 'in 877 days');
    expect(TravelDocument.expiresIn('25.12.2026', now: now), 'in 1 day');
    expect(TravelDocument.expiresIn('24.12.2026', now: now), 'today');
    expect(TravelDocument.expiresIn('', now: now), '');
  });

  test('the status asks for a renewal, not for an RGC', () {
    expect(getDocumentStatusText(daysFromNow(30)), 'Renewal Required');
    expect(getDocumentStatusText(daysFromNow(90)), 'Expiring Soon');
    expect(getDocumentStatusText(daysFromNow(400)), 'Up-to-date');
  });

  testWidgets('the date is picked in the calendar', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: AddTravelDocumentSheet(document: TravelDocument.passport),
      ),
    ));
    expect(find.text('Until when is your passport valid?'), findsOneWidget);

    // Saving without a date opens the calendar instead of saving nothing.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      find.text(DateFormat('d/M/y').format(DateTime.now())),
      findsOneWidget,
    );
  });
}
