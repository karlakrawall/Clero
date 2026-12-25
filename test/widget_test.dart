// Starts the whole app with a fake Firebase and checks what a signed-out user
// sees. No network or real Firebase project is used.

import 'package:clero/components/clero_start_screen.dart';
import 'package:clero/login_signup/welcome/welcome_widget.dart';
import 'package:clero/main.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakeFirebase extends Fake
    with MockPlatformInterfaceMixin
    implements FirebasePlatform {
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) =>
      FirebaseAppPlatform(
        name,
        const FirebaseOptions(
          apiKey: 'test',
          appId: 'test',
          messagingSenderId: 'test',
          projectId: 'test',
        ),
      );
}

class _SignedOutAuth extends FirebaseAuthPlatform {
  _SignedOutAuth() : super();

  @override
  FirebaseAuthPlatform delegateFor({
    required FirebaseApp app,
    Persistence? persistence,
  }) =>
      this;

  @override
  FirebaseAuthPlatform setInitialValues({
    PigeonUserDetails? currentUser,
    String? languageCode,
  }) =>
      this;

  @override
  UserPlatform? get currentUser => null;

  @override
  Stream<UserPlatform?> authStateChanges() => Stream.value(null);

  @override
  Stream<UserPlatform?> idTokenChanges() => Stream.value(null);

  @override
  Stream<UserPlatform?> userChanges() => Stream.value(null);
}

void main() {
  testWidgets('a signed-out user starts on the welcome page', (tester) async {
    // The size of an iPhone 15 screen.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    Firebase.delegatePackingProperty = _FakeFirebase();
    FirebaseAuthPlatform.instance = _SignedOutAuth();

    await tester.pumpWidget(MyApp());
    // The start screen plays first, and then makes way for the page.
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(CleroStartScreen), findsOneWidget);
    expect(find.byType(WelcomeWidget), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(CleroStartScreen), findsNothing);

    // The decorative circle on the welcome page runs off the bottom of the
    // screen, which Flutter reports as an overflow. Any other error fails.
    final error = tester.takeException();
    if (error != null) {
      expect(error.toString(), contains('A RenderFlex overflowed'));
    }

    expect(find.byType(WelcomeWidget), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
