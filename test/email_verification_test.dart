import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/auth/firebase_auth/firebase_user_provider.dart';
import 'package:clero/index.dart';
import 'package:clero/login_signup/verify_email_reminder/verify_email_reminder_widget.dart';

import 'fake_firebase.dart';

const _reminder = 'Please verify your email address.';
const _tooManyRequests =
    'Too many attempts. Please wait a few minutes, then resend the link.';

void main() {
  final auth = FakeAuth();

  setUpAll(() => setUpFakeFirebase(auth));

  setUp(() {
    auth.reset();
    auth.emailVerified = false;
    auth.signIn();
    auth_util.currentUser =
        CleroFirebaseUser(FirebaseAuth.instance.currentUser);
  });

  Future<void> show(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, __) => page),
        GoRoute(
          name: DashboardWidget.routeName,
          path: DashboardWidget.routePath,
          builder: (_, __) => const Scaffold(body: Text('dashboard')),
        ),
        GoRoute(
          name: EmailVerificationSentWidget.routeName,
          path: EmailVerificationSentWidget.routePath,
          builder: (_, __) => const EmailVerificationSentWidget(),
        ),
        GoRoute(
          name: TermsAndConditionsWidget.routeName,
          path: TermsAndConditionsWidget.routePath,
          builder: (_, __) => const TermsAndConditionsWidget(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  group('sign-up', () {
    Future<void> signUp(WidgetTester tester) async {
      await show(tester, const CreateAccount2Widget(emailAddress: testEmail));
      await tester.enterText(find.byType(TextFormField).at(0), testPassword);
      await tester.enterText(find.byType(TextFormField).at(1), testPassword);
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
    }

    testWidgets('sends the email and opens the verification page',
        (tester) async {
      await signUp(tester);

      expect(auth.emailsSent, 1);
      expect(find.text('Verify your email'), findsOneWidget);
    });

    testWidgets('keeps what was entered while the terms are read',
        (tester) async {
      await show(tester, const CreateAccount2Widget(emailAddress: testEmail));
      await tester.enterText(find.byType(TextFormField).at(0), testPassword);
      await tester.enterText(find.byType(TextFormField).at(1), testPassword);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      await tester.tap(find.textContaining('terms & conditions'));
      await tester.pumpAndSettle();
      expect(find.text('Terms & Conditions'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      final page = tester
          .widget<CreateAccount2Widget>(find.byType(CreateAccount2Widget));
      expect(page.emailAddress, testEmail);
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.text('Verify your email'), findsOneWidget);
    });

    testWidgets('still opens the verification page when the email fails',
        (tester) async {
      auth.sendError = FirebaseAuthException(code: 'too-many-requests');
      await signUp(tester);

      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text(_tooManyRequests), findsOneWidget);
    });
  });

  group('verification page', () {
    testWidgets('goes to the dashboard once the link was opened',
        (tester) async {
      await show(tester, const EmailVerificationSentWidget());
      auth.emailVerified = true;
      await tester.tap(find.text('I\'ve verified my email'));
      await tester.pumpAndSettle();

      expect(find.text('dashboard'), findsOneWidget);
    });

    testWidgets('says when the link was not opened yet', (tester) async {
      await show(tester, const EmailVerificationSentWidget());
      await tester.tap(find.text('I\'ve verified my email'));
      await tester.pumpAndSettle();

      expect(find.textContaining('not verified yet'), findsOneWidget);
      expect(find.text('dashboard'), findsNothing);
    });

    testWidgets('says when it cannot check', (tester) async {
      await show(tester, const EmailVerificationSentWidget());
      auth.reloadError = FirebaseAuthException(code: 'network-request-failed');
      await tester.tap(find.text('I\'ve verified my email'));
      await tester.pumpAndSettle();

      expect(find.textContaining('could not check'), findsOneWidget);
    });

    testWidgets('resends the link and reports an error', (tester) async {
      await show(tester, const EmailVerificationSentWidget());
      await tester.tap(find.text('Resend verification link'));
      await tester.pumpAndSettle();
      expect(auth.emailsSent, 1);
      expect(find.textContaining('Verification link sent'), findsOneWidget);

      auth.sendError = FirebaseAuthException(code: 'too-many-requests');
      await tester.tap(find.text('Resend verification link'));
      await tester.pumpAndSettle();
      expect(auth.emailsSent, 1);
      expect(find.text(_tooManyRequests), findsOneWidget);
    });

    testWidgets('does not block users who verify later', (tester) async {
      await show(tester, const EmailVerificationSentWidget());
      await tester.tap(find.text('Verify later'));
      await tester.pumpAndSettle();

      expect(find.text('dashboard'), findsOneWidget);
    });
  });

  group('reminder', () {
    const page = Scaffold(body: VerifyEmailReminderWidget());

    testWidgets('resends the link', (tester) async {
      await show(tester, page);
      expect(find.text(_reminder), findsOneWidget);

      await tester.tap(find.text('Resend link'));
      await tester.pumpAndSettle();
      expect(auth.emailsSent, 1);
    });

    testWidgets('disappears when the user returns after verifying',
        (tester) async {
      await show(tester, page);
      auth.emailVerified = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(find.text(_reminder), findsNothing);
    });

    testWidgets('is hidden for verified users', (tester) async {
      auth.emailVerified = true;
      auth.signIn();
      await show(tester, page);

      expect(find.text(_reminder), findsNothing);
    });
  });
}
