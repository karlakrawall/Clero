import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart';
import 'package:clero/components/clero_nav_bar.dart';
import 'package:clero/components/clero_tab_page.dart';
import 'package:clero/flutter_flow/custom_functions.dart';
import 'package:clero/flutter_flow/flutter_flow_theme.dart';
import 'package:clero/home/modal_bottom_sheet_medical/modal_bottom_sheet_medical_widget.dart';
import 'package:clero/home/notifications/clero_notification.dart';
import 'package:clero/home/notifications/notification_bell.dart';
import 'package:clero/home/notifications/notification_dot.dart';
import 'package:clero/home/notifications/notifications_drawer.dart';
import 'package:clero/home/notifications/notifications_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_firebase.dart';

String daysFromNow(int days) {
  final now = DateTime.now();
  return DateFormat('dd.MM.yyyy')
      .format(DateTime(now.year, now.month, now.day + days));
}

UsersRecord user(Map<String, dynamic> data) =>
    UsersRecord.getDocumentFromData(data, UsersRecord.collection.doc('user-1'));

DeadlinesRecord deadline(String name, DateTime date) =>
    DeadlinesRecord.getDocumentFromData(
      createDeadlinesRecordData(name: name, deadline: date),
      DeadlinesRecord.collection.doc(name),
    );

void main() {
  setUpAll(() => setUpFakeFirebase(FakeAuth()));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FakeFirestore.queryResults.clear();
    FakeFirestore.queryError = null;
    auth_util.currentUser = _User();
  });
  tearDown(() {
    auth_util.currentUser = null;
    auth_util.currentUserDocument = null;
  });

  CleroNotification? only(
    Map<String, dynamic> data, {
    required DateTime now,
  }) =>
      notificationsFor(user(data), [], now: now).singleOrNull;

  test('nothing to do without dates or while everything is far away', () {
    expect(notificationsFor(null, []), isEmpty);
    expect(notificationsFor(user({}), []), isEmpty);
    expect(
      notificationsFor(
        user(createUsersRecordData(
          atA320: true,
          recencyDateA320: daysFromNow(200),
          recencyDateRGC: daysFromNow(200),
          medicalDeadline: daysFromNow(200),
          passportDeadline: daysFromNow(400),
          visaDeadline: daysFromNow(400),
        )),
        [],
      ),
      isEmpty,
    );
  });

  test('a date is listed exactly while its bar is red', () {
    for (final days in [1, 30, 76, 77, 78, 79, 100]) {
      final date = daysFromNow(days);
      final notifications = notificationsFor(
        user(createUsersRecordData(medicalDeadline: date)),
        [],
      );
      expect(
        notifications.isNotEmpty,
        getProgressBarColor(date) == CleroColors.statusRed,
        reason: '$days days',
      );
    }
  });

  test('a recency counts to the FP deadline, then to its end', () {
    final data = createUsersRecordData(
      atA320: true,
      recencyDateA320: '31.01.2027',
    );
    final before = only(data, now: DateTime(2026, 11, 30, 18))!;
    expect(before.title, 'Airbus 320 recency');
    expect(
      before.text,
      'Flight required. Submit your FP by 03.12.2026. Valid until 31.01.2027.',
    );
    expect(before.dueText, 'in 3 days');
    expect(only(data, now: DateTime(2026, 12, 3, 18))!.dueText, 'today');

    final after = only(data, now: DateTime(2026, 12, 24))!;
    expect(after.text, contains('The FP deadline was 03.12.2026.'));
    expect(after.dueText, 'in 38 days');

    final expired = only(data, now: DateTime(2027, 2, 1))!;
    expect(expired.title, 'Airbus 320 recency has expired');
    expect(expired.dueText, 'yesterday');
  });

  test('an aircraft the user does not fly is left out', () {
    final data = createUsersRecordData(
      atA320: false,
      recencyDateA320: '31.01.2027',
    );
    expect(only(data, now: DateTime(2027, 1, 1)), isNull);
  });

  test('a passport counts to the day to renew it', () {
    // Has to be renewed by 20.11.2028.
    final data = createUsersRecordData(passportDeadline: '19.05.2029');
    expect(only(data, now: DateTime(2028, 9, 3)), isNull);
    expect(only(data, now: DateTime(2028, 9, 4))!.dueText, 'in 77 days');
    expect(only(data, now: DateTime(2028, 11, 25))!.dueText, '5 days ago');
    expect(
      only(data, now: DateTime(2029, 5, 20))!.title,
      'Your passport has expired',
    );
  });

  test('it is new again on the days of the reminders and once it expired', () {
    final data = createUsersRecordData(medicalDeadline: '31.03.2027');
    String key(DateTime now) => only(data, now: now)!.key;
    final first = key(DateTime(2027, 2, 1));
    expect(key(DateTime(2027, 2, 28)), first);
    final month = key(DateTime(2027, 3, 1));
    expect(month, isNot(first));
    expect(key(DateTime(2027, 3, 27)), month);
    final days = key(DateTime(2027, 3, 28));
    expect(days, isNot(month));
    expect(key(DateTime(2027, 3, 31)), days);
    expect(key(DateTime(2027, 4, 1)), isNot(days));
  });

  test('chosen deadlines are listed for their last 3 days, sorted by day', () {
    final now = DateTime(2027, 1, 2, 12);
    final notifications = notificationsFor(
      user({
        'medicalDeadline': '04.01.2027',
        'notifyDeadlines': {
          'Past': 'monthly',
          'Today': Timestamp.fromDate(DateTime(2027, 1, 2)),
          'Soon': 'monthly',
          'Later': 'monthly',
        },
      }),
      [
        deadline('Past', DateTime(2027, 1, 1)),
        deadline('Today', DateTime(2027, 1, 2)),
        deadline('Not chosen', DateTime(2027, 1, 3)),
        deadline('Soon', DateTime(2027, 1, 5)),
        deadline('Later', DateTime(2027, 1, 6)),
      ],
      now: now,
    );
    expect(
      [for (final item in notifications) item.title],
      ['Today', 'Renew your medical', 'Soon'],
    );
    expect(notifications.last.text, 'The last day is Tuesday, 5 January.');
  });

  group('on Home', () {
    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final router = GoRouter(routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(
            body: SafeArea(child: NotificationBell()),
          ),
        ),
        GoRoute(
          name: NotificationsWidget.routeName,
          path: NotificationsWidget.routePath,
          builder: (_, __) => const NotificationsWidget(),
        ),
      ]);
      addTearDown(router.dispose);
      // A new key starts from scratch, like opening the app again.
      await tester.pumpWidget(
        MaterialApp.router(key: UniqueKey(), routerConfig: router),
      );
      await tester.pumpAndSettle();
    }

    final dot = find.byType(NotificationDot);

    testWidgets('the dot goes away once the list was opened', (tester) async {
      auth_util.currentUserDocument = user({
        'medicalDeadline': daysFromNow(20),
        'notifyDeadlines': {'0': 'monthly'},
      });
      FakeFirestore.queryResults['deadlines'] = [
        {
          'name': 'FP Submission',
          'deadline': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: 1)),
          ),
        },
      ];
      await open(tester);
      expect(dot, findsOneWidget);
      expect(find.bySemanticsLabel('Notifications, new'), findsOneWidget);

      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      // As a notification, and with the switch to undo it.
      expect(find.text('FP Submission'), findsNWidgets(2));
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('Renew your medical'), findsOneWidget);
      expect(dot, findsNWidgets(2));

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationBell), findsOneWidget);
      expect(dot, findsNothing);

      // It is remembered, until there is something new.
      await open(tester);
      expect(dot, findsNothing);
      auth_util.currentUserDocument =
          user(createUsersRecordData(medicalDeadline: daysFromNow(2)));
      await open(tester);
      expect(dot, findsOneWidget);
    });

    testWidgets('another user on the same phone gets their own dot',
        (tester) async {
      auth_util.currentUserDocument =
          user(createUsersRecordData(medicalDeadline: daysFromNow(20)));
      await open(tester);
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();

      auth_util.currentUser = _User('user-2');
      await open(tester);
      expect(dot, findsOneWidget);
    });

    testWidgets('without notifications there is a friendly note',
        (tester) async {
      auth_util.currentUserDocument = user({});
      await open(tester);
      expect(dot, findsNothing);
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(find.text('You’re all caught up'), findsOneWidget);
    });

    testWidgets('the list does not wait for deadlines that fail to load',
        (tester) async {
      auth_util.currentUserDocument = user({});
      FakeFirestore.queryError = StateError('denied');
      await open(tester);
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(find.text('You’re all caught up'), findsOneWidget);
    });

    testWidgets('on a tablet it opens as a drawer', (tester) async {
      tester.view.physicalSize = const Size(1180, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      auth_util.currentUserDocument =
          user(createUsersRecordData(medicalDeadline: daysFromNow(20)));
      await tester.pumpWidget(const MaterialApp(
        home: CleroTabPage(
          tab: CleroTab.home,
          headerAction: NotificationBell(),
          sideDrawer: NotificationsDrawer(),
          sections: [Text('home')],
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byType(NotificationsDrawer)).dx, 1180.0);
      expect(find.text('home'), findsOneWidget);

      // The pop-up opens above the drawer and leads back to it.
      await tester.tap(find.text('Renew your medical'));
      await tester.pumpAndSettle();
      expect(find.byType(ModalBottomSheetMedicalWidget), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Renew your medical'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Renew your medical'), findsNothing);
      expect(dot, findsNothing);
    });

    testWidgets('a tap opens the date to update', (tester) async {
      auth_util.currentUserDocument =
          user(createUsersRecordData(medicalDeadline: daysFromNow(20)));
      await open(tester);
      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Renew your medical'));
      await tester.pumpAndSettle();
      expect(find.byType(ModalBottomSheetMedicalWidget), findsOneWidget);
    });
  });
}

class _User extends Fake implements BaseAuthUser {
  _User([this.uid = 'user-1']);

  @override
  bool get loggedIn => true;

  @override
  final String uid;
}
