import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart';
import 'package:clero/backend/push_notifications/push_notifications.dart';
import 'package:clero/home/deadline_reminders/chosen_deadlines.dart';
import 'package:clero/home/deadline_reminders/deadline_reminder.dart';
import 'package:clero/home/deadline_reminders/deadline_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_firebase.dart';

DeadlinesRecord deadline(String id, DateTime date, {bool monthly = true}) =>
    DeadlinesRecord.getDocumentFromData(
      createDeadlinesRecordData(
        name: '\t$id',
        deadline: date,
        repeatsMonthly: monthly,
      ),
      DeadlinesRecord.collection.doc(id),
    );

final soon = DateTime.now().add(const Duration(days: 10));

void choose(List<String> ids) =>
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData(
      {'notifyDeadlines': ids},
      UsersRecord.collection.doc('user-1'),
    );

void main() {
  final auth = FakeAuth();
  setUpAll(() => setUpFakeFirebase(auth));
  setUp(() {
    auth.signIn();
    auth_util.currentUser = _User();
    FakeFirestore.updates.clear();
    choose([]);
  });
  tearDown(() {
    auth.reset();
    auth_util.currentUser = null;
    auth_util.currentUserDocument = null;
  });

  Future<void> show(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  Finder toggle() => find.byType(Switch);
  bool isOn(WidgetTester tester) => tester.widget<Switch>(toggle()).value;

  test('the last day is shown until it has passed', () {
    final record = deadline('Bidding', DateTime(2027, 1, 8, 2));
    expect(record.title, 'Bidding');
    expect(record.lastDay(now: DateTime(2027, 1, 8, 20)), 'Friday, 8 January');
    expect(record.lastDay(now: DateTime(2027, 1, 9)), isNull);
  });

  testWidgets('a deadline is chosen and undone in its sheet', (tester) async {
    final push = _FakePush();
    await show(
      tester,
      DeadlineSheet(deadline: deadline('Bidding', soon), push: push),
    );
    expect(find.text('Bidding'), findsOneWidget);
    expect(find.textContaining('every month'), findsOneWidget);
    expect(isOn(tester), isFalse);

    await tester.tap(toggle());
    await tester.pumpAndSettle();
    expect(isOn(tester), isTrue);
    expect(push.turnedOn, ['user-1']);
    await tester.tap(toggle());
    await tester.pumpAndSettle();
    expect(isOn(tester), isFalse);
    expect(FakeFirestore.updates, [
      {
        'notifyDeadlines': FieldValue.arrayUnion(['Bidding'])
      },
      {
        'notifyDeadlines': FieldValue.arrayRemove(['Bidding'])
      },
    ]);
  });

  testWidgets('it says so when the phone blocks notifications', (tester) async {
    final push = _FakePush()..isAllowed = false;
    await show(
      tester,
      DeadlineSheet(
        deadline: deadline('GP Submission', soon, monthly: false),
        push: push,
      ),
    );
    expect(find.textContaining('every month'), findsNothing);
    await tester.tap(toggle());
    await tester.pumpAndSettle();
    // The choice still counts, for the list under the bell.
    expect(isOn(tester), isTrue);
    expect(find.textContaining('are blocked'), findsOneWidget);
  });

  testWidgets('the sheet warns when notifications are off', (tester) async {
    choose(['Bidding']);
    await show(
      tester,
      DeadlineSheet(deadline: deadline('Bidding', soon), push: _FakePush()),
    );
    await tester.pumpAndSettle();
    expect(isOn(tester), isTrue);
    expect(find.textContaining('off on this phone'), findsOneWidget);
  });

  testWidgets('only chosen deadlines are listed, also past ones',
      (tester) async {
    choose(['Bidding', 'Old']);
    final deadlines = [
      deadline('Old', DateTime(2025)),
      deadline('Bidding', soon),
      deadline('Flight Request', soon),
    ];
    await show(tester, ChosenDeadlines(deadlines: deadlines));
    expect(find.text('Bidding'), findsOneWidget);
    expect(find.text('No new date yet'), findsOneWidget);
    expect(find.text('Flight Request'), findsNothing);

    // A row that is switched off stays, to switch it on again.
    await tester.tap(toggle().last);
    expect(FakeFirestore.updates, [
      {
        'notifyDeadlines': FieldValue.arrayRemove(['Bidding'])
      },
    ]);
    choose(['Old']);
    await show(tester, ChosenDeadlines(deadlines: [...deadlines]));
    await tester.pumpAndSettle();
    expect(find.text('Bidding'), findsOneWidget);
    expect(tester.widget<Switch>(toggle().last).value, isFalse);
  });

  testWidgets('without a choice there is no list', (tester) async {
    await show(tester, ChosenDeadlines(deadlines: [deadline('Bidding', soon)]));
    expect(toggle(), findsNothing);
    expect(find.text('Your deadline reminders'), findsNothing);
  });
}

class _User extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String get uid => 'user-1';
}

class _FakePush extends Fake implements PushNotifications {
  bool isAllowed = true;
  final turnedOn = <String>[];

  @override
  Future<bool> isOn(String uid) async => turnedOn.contains(uid);

  @override
  Future<bool> turnOn(String uid) async {
    if (isAllowed) {
      turnedOn.add(uid);
    }
    return isAllowed;
  }
}
