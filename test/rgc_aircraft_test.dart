import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart';
import 'package:clero/components/clero_sheet.dart';
import 'package:clero/home/modal_bottom_sheet_add_r_g_c/modal_bottom_sheet_add_r_g_c_widget.dart';
import 'package:clero/home/rgc_aircraft/rgc_aircraft_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_firebase.dart';

const question = 'Do you want to update your aircraft types?';

UsersRecord user(Map<String, dynamic> data) =>
    UsersRecord.getDocumentFromData(data, UsersRecord.collection.doc('user-1'));

/// An RGC counts as a landing with every aircraft type, if the user agrees.
void main() {
  setUpAll(() => setUpFakeFirebase(FakeAuth()));
  setUp(FakeFirestore.updates.clear);
  tearDown(() {
    auth_util.currentUser = null;
    auth_util.currentUserDocument = null;
  });

  test('only the aircraft the user flies are updated', () {
    final landing = landingsFromRgc(
      user(createUsersRecordData(atA220: true, aTBeoing: true)),
      'December',
      '2026',
    );
    expect(landing, {
      'lastLandingMonthA220': 'December',
      'lastLandingYearA220': '2026',
      'recencyDateA220': '30.06.2027',
      'lastLandingMonthBoeing': 'December',
      'lastLandingYearBoeing': '2026',
      'recencyDateBeoing': '30.06.2027',
    });
    expect(landingsFromRgc(user({}), 'December', '2026'), isEmpty);
    expect(landingsFromRgc(null, 'December', '2026'), isEmpty);
  });

  test('a landing after the RGC stays the last one', () {
    final landing = landingsFromRgc(
      user(createUsersRecordData(
        atA320: true,
        lastLandingMonthA320: 'January',
        lastLandingYearA320: '2027',
        atA330340: true,
        lastLandingMonthA330340: 'November',
        lastLandingYearA330340: '2026',
      )),
      'December',
      '2026',
    );
    expect(landing, {
      'lastLandingMonthA330340': 'December',
      'lastLandingYearA330340': '2026',
      'recencyDateA330340': '30.06.2027',
    });
  });

  Future<void> saveRgc(WidgetTester tester, UsersRecord document) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    auth_util.currentUser = _SignedInUser();
    auth_util.currentUserDocument = document;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              showCleroSheet(context, const ModalBottomSheetAddRGCWidget()),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsOneWidget);
    expect(FakeFirestore.updates.single['rgcGracePeriod'], 'May, June, July');
    FakeFirestore.updates.clear();
  }

  // One of the years that the list always offers.
  final year = '${DateTime.now().year}';
  final rgc = createUsersRecordData(lastMonthRGC: 'June', lastYearRGC: year);

  testWidgets('"Yes, update!" saves the landings', (tester) async {
    await saveRgc(tester, user({...rgc, 'AT_A320': true}));
    await tester.tap(find.text('Yes, update!'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);
    expect(FakeFirestore.updates, [
      {
        'lastLandingMonthA320': 'June',
        'lastLandingYearA320': year,
        'recencyDateA320': '31.12.$year',
      }
    ]);
  });

  testWidgets('"Don’t update" changes nothing', (tester) async {
    await saveRgc(tester, user({...rgc, 'AT_A320': true}));
    await tester.tap(find.text('Don’t update'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);
    expect(FakeFirestore.updates, isEmpty);
  });

  testWidgets('without aircraft types, "Yes" asks for them first',
      (tester) async {
    await saveRgc(tester, user(rgc));
    await tester.tap(find.text('Yes, update!'));
    await tester.pumpAndSettle();
    expect(find.text('Which aircraft types do you fly?'), findsOneWidget);
    // Firebase reports the choice back to the app.
    auth_util.currentUserDocument = user({...rgc, 'AT_A220': true});
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(FakeFirestore.updates.single['lastLandingMonthA220'], 'June');
  });
}

class _SignedInUser extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String? get uid => 'user-1';
}
