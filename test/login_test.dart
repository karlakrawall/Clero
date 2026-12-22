import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/index.dart';

import 'fake_firebase.dart';

const _emptyEmailWarning = 'Please enter a valid Swiss email address';
const _emptyPasswordWarning = 'Please enter your password';

void main() {
  final auth = FakeAuth();

  setUpAll(() => setUpFakeFirebase(auth));

  setUp(() {
    auth.reset();
    auth_util.currentUser = null;
  });

  Future<void> logIn(
    WidgetTester tester, {
    String email = testEmail,
    String password = testPassword,
  }) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: LoginWidget.routePath,
      routes: [
        GoRoute(
          name: LoginWidget.routeName,
          path: LoginWidget.routePath,
          builder: (_, __) => const LoginWidget(),
        ),
        GoRoute(
          name: DashboardWidget.routeName,
          path: DashboardWidget.routePath,
          builder: (_, __) => const Scaffold(body: Text('dashboard')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out user with a verified email reaches the dashboard',
      (tester) async {
    await logIn(tester);

    expect(auth.signInAttempts, 1);
    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('a wrong password shows the error and stays on the login page',
      (tester) async {
    await logIn(tester, password: 'wrong');

    expect(auth.signInAttempts, 1);
    expect(find.text('Error: Wrong credentials'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text(_emptyEmailWarning), findsNothing);
    expect(find.text(_emptyPasswordWarning), findsNothing);
  });

  testWidgets('an unverified user can log in while verification is not set up',
      (tester) async {
    auth.emailVerified = false;
    await logIn(tester);

    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('empty fields show their warnings without signing in',
      (tester) async {
    await logIn(tester, email: ' ', password: '');

    expect(auth.signInAttempts, 0);
    expect(find.text(_emptyEmailWarning), findsOneWidget);
    expect(find.text(_emptyPasswordWarning), findsOneWidget);
  });

  testWidgets('only the empty field shows a warning', (tester) async {
    await logIn(tester, password: '');

    expect(auth.signInAttempts, 0);
    expect(find.text(_emptyEmailWarning), findsNothing);
    expect(find.text(_emptyPasswordWarning), findsOneWidget);
  });
}
