import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart';
import 'package:clero/backend/push_notifications/push_notifications.dart';
import 'package:clero/deadline_calculator/result/result_widget.dart';
import 'package:clero/home/deadline_reminders/calculated_deadline.dart';
import 'package:clero/home/deadline_reminders/chosen_deadlines.dart';
import 'package:clero/home/notifications/clero_notification.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fake_firebase.dart';

UsersRecord user(Map<String, dynamic> data) =>
    UsersRecord.getDocumentFromData(data, UsersRecord.collection.doc('user-1'));

String inDays(int days) => DateFormat('dd.MM.yyyy')
    .format(DateUtils.addDaysToDate(DateTime.now(), days));

CalculatedDeadline flightRequest(String day) =>
    CalculatedDeadline.tryParse(name: 'Flight Request', day: day)!;

/// What the profile holds once [day] is chosen.
Map<String, dynamic> chosen(String day) => {
      'calculatedDeadlines': {
        flightRequest(day).key: {'name': 'Flight Request', 'day': day},
      },
    };

void main() {
  final auth = FakeAuth();
  setUpAll(() => setUpFakeFirebase(auth));
  setUp(() {
    auth.signIn();
    auth_util.currentUser = _User();
    auth_util.currentUserDocument = user({});
    FakeFirestore.updates.clear();
  });
  tearDown(() {
    auth.reset();
    auth_util.currentUser = null;
    auth_util.currentUserDocument = null;
  });

  test('it is under the bell for its last 3 days', () {
    final data = user(chosen('19.01.2027'));
    List<CleroNotification> on(DateTime now) =>
        notificationsFor(data, [], now: now);
    expect(on(DateTime(2027, 1, 15)), isEmpty);
    expect(on(DateTime(2027, 1, 16)).single.title, 'Flight Request');
    expect(on(DateTime(2027, 1, 19, 23)).single.dueText, 'today');
    expect(on(DateTime(2027, 1, 20)), isEmpty);
  });

  test('it is not listed twice if it is a chosen shared deadline', () {
    final shared = DeadlinesRecord.getDocumentFromData(
      createDeadlinesRecordData(
        name: '\tFlight request',
        deadline: DateTime(2027, 1, 19, 2),
      ),
      DeadlinesRecord.collection.doc('fr'),
    );
    final now = DateTime(2027, 1, 17);
    final data = chosen('19.01.2027');
    expect(notificationsFor(user(data), [shared], now: now), hasLength(1));
    data['notifyDeadlines'] = {'fr': 'monthly'};
    expect(notificationsFor(user(data), [shared], now: now), hasLength(1));
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> showResult(
    WidgetTester tester,
    String deadline, {
    PushNotifications? push,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: ResultWidget(
        key: UniqueKey(),
        requestDeadline: deadline,
        daysRemaining: 'in 10 days',
        selectedDate: '15/3/2027',
        submissionOpensIn: 'N/A',
        submissionOpen: 'false',
        requestTypeFR: true,
        push: push,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the result is chosen and undone', (tester) async {
    final day = inDays(10);
    final key = 'calculatedDeadlines.${flightRequest(day).key}';
    final push = _FakePush()..isTurnedOn = true;
    await showResult(tester, day, push: push);
    await tap(tester, find.text('Get notified'));
    expect(find.byType(AlertDialog), findsNothing);

    auth_util.currentUserDocument = user(chosen(day));
    await showResult(tester, day, push: push);
    expect(find.text('Get notified'), findsNothing);
    expect(find.textContaining('You are notified'), findsOneWidget);
    await tap(tester, find.text('Don’t notify me'));
    expect(FakeFirestore.updates, [
      {
        key: {'name': 'Flight Request', 'day': day},
      },
      {key: FieldValue.delete()},
    ]);
  });

  testWidgets('it says so when the deadline is too close', (tester) async {
    auth_util.currentUserDocument = user(chosen(inDays(1)));
    await showResult(tester, inDays(1));
    expect(find.textContaining('too close'), findsOneWidget);
  });

  testWidgets('it promises no message when notifications are off',
      (tester) async {
    auth_util.currentUserDocument = user(chosen(inDays(10)));
    await showResult(tester, inDays(10), push: _FakePush());
    expect(find.textContaining('You are notified'), findsNothing);
    expect(find.textContaining('Notifications are off'), findsOneWidget);
  });

  testWidgets('a missed deadline has no button', (tester) async {
    await showResult(tester, 'You have missed the deadline...');
    expect(find.text('Get notified'), findsNothing);
  });

  testWidgets('choosing forgets the deadlines that are over', (tester) async {
    auth_util.currentUserDocument = user(chosen('19.01.2025'));
    await flightRequest(inDays(10)).setReminder(true);
    expect(
      FakeFirestore.updates.single,
      containsPair(
        'calculatedDeadlines.flightrequest-2025-01-19',
        FieldValue.delete(),
      ),
    );
  });

  testWidgets('it asks to switch notifications on', (tester) async {
    final push = _FakePush();
    await showResult(tester, inDays(10), push: push);
    await tap(tester, find.text('Get notified'));
    expect(find.text('Switch on notifications?'), findsOneWidget);
    await tap(tester, find.text('Not now'));
    expect(push.isTurnedOn, isFalse);
    // The choice counts anyway, for the list under the bell.
    expect(FakeFirestore.updates, hasLength(1));

    await tap(tester, find.text('Get notified'));
    await tap(tester, find.text('Switch on'));
    expect(push.isTurnedOn, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('blocked notifications lead to the iPhone settings',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final push = _FakePush()..isBlocked = true;
    await showResult(tester, inDays(10), push: push);
    await tap(tester, find.text('Get notified'));
    await tap(tester, find.text('Switch on'));
    expect(find.text('Notifications are blocked'), findsOneWidget);
    expect(push.isWaiting, isFalse);
    await tap(tester, find.text('Open settings'));
    expect(push.isWaiting, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('it is listed under the bell with a switch', (tester) async {
    final day = inDays(10);
    auth_util.currentUserDocument = user(chosen(day));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: ChosenDeadlines(deadlines: [])),
    ));
    expect(find.text('Flight Request'), findsOneWidget);
    await tap(tester, find.byType(Switch));
    expect(FakeFirestore.updates, [
      {
        'calculatedDeadlines.${flightRequest(day).key}': FieldValue.delete(),
      },
    ]);
  });
}

class _User extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String get uid => 'user-1';
}

class _FakePush extends Fake implements PushNotifications {
  bool isBlocked = false;
  bool isTurnedOn = false;

  @override
  bool? wasOn(String uid) => isTurnedOn;

  @override
  Listenable get changes => ValueNotifier(0);
  bool isWaiting = false;

  @override
  Future<bool> isOn(String uid) async => isTurnedOn;

  @override
  Future<bool> turnOn(String uid) async => isTurnedOn = !isBlocked;

  @override
  void turnOnWhenAllowed(String uid) => isWaiting = true;
}
