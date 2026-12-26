import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart';
import 'package:clero/backend/push_notifications/push_notifications.dart';
import 'package:clero/components/clero_radio_row.dart';
import 'package:clero/components/clero_sheet.dart';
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

void choose(Map<String, dynamic> choices) =>
    auth_util.currentUserDocument = _user(choices);

UsersRecord _user(Map<String, dynamic> choices) =>
    UsersRecord.getDocumentFromData(
      {'notifyDeadlines': choices},
      UsersRecord.collection.doc('user-1'),
    );

void main() {
  final auth = FakeAuth();
  setUpAll(() => setUpFakeFirebase(auth));
  setUp(() {
    auth.signIn();
    auth_util.currentUser = _User();
    FakeFirestore.updates.clear();
    choose({});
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

  test('"Once" ends when the deadline passes or moves to the next month', () {
    final user =
        _user({'Bidding': Timestamp.fromDate(DateTime(2027, 1, 8, 2))});
    ReminderMode? mode(DateTime date, DateTime now) =>
        deadline('Bidding', date).reminderOf(user, now: now);
    expect(
      mode(DateTime(2027, 1, 8, 2), DateTime(2027, 1, 8, 20)),
      ReminderMode.once,
    );
    expect(mode(DateTime(2027, 1, 8, 2), DateTime(2027, 1, 9)), isNull);
    // Corrected by two days.
    expect(
      mode(DateTime(2027, 1, 10, 2), DateTime(2027, 1, 9)),
      ReminderMode.once,
    );
    expect(mode(DateTime(2027, 2, 8, 2), DateTime(2027, 1, 9)), isNull);
  });

  test('the message goes out 3 days before at 9:00', () {
    final record = deadline('Bidding', DateTime(2027, 1, 8, 2));
    expect(record.isTooLateToSend(now: DateTime(2027, 1, 5, 8)), isFalse);
    expect(record.isTooLateToSend(now: DateTime(2027, 1, 5, 9)), isTrue);
    expect(record.isTooLateToSend(now: DateTime(2027, 1, 6, 1)), isTrue);
  });

  /// Opens the sheet above a page, as on Home.
  Future<void> openSheet(
    WidgetTester tester,
    DeadlinesRecord record, {
    PushNotifications? push,
  }) async {
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showCleroSheet(
            context,
            DeadlineSheet(deadline: record, push: push),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final sheet = find.byType(DeadlineSheet);

  testWidgets('a deadline is chosen once, monthly or not at all',
      (tester) async {
    final push = _FakePush();
    final record = deadline('Bidding', soon);
    await openSheet(tester, record, push: push);
    expect(find.text('Bidding'), findsOneWidget);
    expect(isOn(tester), isFalse);
    expect(find.text('Every month'), findsNothing);
    bool isSelected(String title) => tester
        .widget<CleroRadioRow>(find.widgetWithText(CleroRadioRow, title))
        .isSelected;

    // Nothing is saved before "Save".
    await tap(tester, toggle());
    expect(isSelected('Once'), isTrue);
    expect(FakeFirestore.updates, isEmpty);
    expect(push.turnedOn, isEmpty);
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Switch on'));
    expect(sheet, findsNothing);
    expect(push.turnedOn, ['user-1']);

    choose({'Bidding': Timestamp.fromDate(soon)});
    await openSheet(tester, record, push: push);
    expect(isSelected('Once'), isTrue);
    await tap(tester, find.text('Every month'));
    expect(isSelected('Once'), isFalse);
    await tap(tester, find.text('Save'));

    choose({'Bidding': 'monthly'});
    await openSheet(tester, record, push: push);
    expect(isSelected('Every month'), isTrue);
    await tap(tester, toggle());
    await tap(tester, find.text('Save'));
    expect(FakeFirestore.updates, [
      {'notifyDeadlines.Bidding': Timestamp.fromDate(soon)},
      {'notifyDeadlines.Bidding': 'monthly'},
      {'notifyDeadlines.Bidding': FieldValue.delete()},
    ]);
  });

  testWidgets('"Cancel" asks before a change is lost', (tester) async {
    await openSheet(tester, deadline('Bidding', soon));
    await tap(tester, toggle());
    await tap(tester, find.text('Cancel'));
    await tap(tester, find.text('Discard'));
    expect(sheet, findsNothing);
    expect(FakeFirestore.updates, isEmpty);

    // Without a change it closes right away.
    await openSheet(tester, deadline('Bidding', soon));
    await tap(tester, find.text('Cancel'));
    expect(sheet, findsNothing);
  });

  testWidgets('it says so when the last day is too close', (tester) async {
    await show(
      tester,
      DeadlineSheet(
        deadline: deadline(
          'Bidding',
          DateTime.now().add(const Duration(days: 1)),
        ),
      ),
    );
    expect(find.textContaining('too close'), findsNothing);
    await tester.tap(toggle());
    await tester.pumpAndSettle();
    expect(find.textContaining('too close'), findsOneWidget);
    await tester.tap(find.text('Every month'));
    await tester.pumpAndSettle();
    expect(find.textContaining('too close'), findsNothing);
  });

  testWidgets('it says so when the phone blocks notifications', (tester) async {
    final push = _FakePush()..isAllowed = false;
    await openSheet(
      tester,
      deadline('GP Submission', soon, monthly: false),
      push: push,
    );
    await tap(tester, toggle());
    // It has no fixed next date.
    expect(find.text('Every month'), findsNothing);
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Switch on'));
    // The choice still counts, for the list under the bell.
    expect(FakeFirestore.updates, hasLength(1));
    expect(sheet, findsNothing);
    expect(find.textContaining('Allow notifications'), findsOneWidget);
  });

  testWidgets('the sheet warns when notifications are off', (tester) async {
    choose({'Bidding': 'monthly'});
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
    choose({
      'Bidding': Timestamp.fromDate(soon),
      'Old': 'monthly',
      'Done': Timestamp.fromDate(DateTime(2025)),
    });
    final deadlines = [
      deadline('Old', DateTime(2025)),
      deadline('Done', DateTime(2025)),
      deadline('Bidding', soon),
      deadline('Flight Request', soon),
    ];
    await show(tester, ChosenDeadlines(deadlines: deadlines));
    expect(find.text('Bidding'), findsOneWidget);
    expect(find.textContaining('· Once'), findsOneWidget);
    expect(find.text('No new date yet · Every month'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    expect(find.text('Flight Request'), findsNothing);

    // A row that is switched off stays, to switch it on again.
    await tester.tap(toggle().last);
    expect(FakeFirestore.updates, [
      {'notifyDeadlines.Bidding': FieldValue.delete()},
    ]);
    choose({'Old': 'monthly'});
    await show(tester, ChosenDeadlines(deadlines: [...deadlines]));
    await tester.pumpAndSettle();
    expect(find.text('Bidding'), findsOneWidget);
    expect(tester.widget<Switch>(toggle().last).value, isFalse);

    // It comes back as it was.
    FakeFirestore.updates.clear();
    await tester.tap(toggle().last);
    expect(FakeFirestore.updates, [
      {'notifyDeadlines.Bidding': Timestamp.fromDate(soon)},
    ]);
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
