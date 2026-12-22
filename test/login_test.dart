import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/index.dart';

const _email = 'crew@swiss.com';
const _password = 'correct-password';
const _emptyEmailWarning = 'Please enter a valid Swiss email address';
const _emptyPasswordWarning = 'Please enter your password';

void main() {
  final auth = _FakeAuth();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    FirebasePlatform.instance = _FakeCore();
    FirebaseAuthPlatform.instance = auth;
    FirebaseFirestorePlatform.instance = _FakeFirestore();
    await Firebase.initializeApp();
  });

  setUp(() {
    auth.reset();
    auth_util.currentUser = null;
  });

  Future<void> logIn(
    WidgetTester tester, {
    String email = _email,
    String password = _password,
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
        GoRoute(
          name: EmailVerificationSentWidget.routeName,
          path: EmailVerificationSentWidget.routePath,
          builder: (_, __) => const Scaffold(body: Text('verify email')),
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

  testWidgets('an unverified user is signed in but sent to verify the email',
      (tester) async {
    auth.emailVerified = false;
    await logIn(tester);

    expect(find.text('verify email'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
    expect(find.text('Please verify your email address before logging in.'),
        findsOneWidget);
    expect(auth.currentUser, isNotNull);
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

const _options = FirebaseOptions(
  apiKey: 'test',
  appId: 'test',
  messagingSenderId: 'test',
  projectId: 'test',
);

class _FakeCore extends FirebasePlatform {
  final _app = FirebaseAppPlatform(defaultFirebaseAppName, _options);

  @override
  List<FirebaseAppPlatform> get apps => [_app];

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) => _app;

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async =>
      _app;
}

/// Accepts [_email] with [_password] and rejects everything else.
class _FakeAuth extends FirebaseAuthPlatform {
  bool emailVerified = true;
  int signInAttempts = 0;

  @override
  UserPlatform? currentUser;

  void reset() {
    emailVerified = true;
    signInAttempts = 0;
    currentUser = null;
  }

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    PigeonUserDetails? currentUser,
    String? languageCode,
  }) =>
      this;

  @override
  Future<UserCredentialPlatform> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    signInAttempts++;
    if (email != _email || password != _password) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Wrong credentials',
      );
    }
    currentUser = _FakeUser(this, emailVerified: emailVerified);
    return _FakeCredential(auth: this, user: currentUser);
  }
}

class _FakeCredential extends UserCredentialPlatform {
  _FakeCredential({required super.auth, super.user});
}

class _FakeMultiFactor extends MultiFactorPlatform {
  _FakeMultiFactor(super.auth);
}

class _FakeUser extends UserPlatform {
  _FakeUser(FirebaseAuthPlatform auth, {required bool emailVerified})
      : super(
          auth,
          _FakeMultiFactor(auth),
          PigeonUserDetails(
            userInfo: PigeonUserInfo(
              uid: 'user-1',
              email: _email,
              isAnonymous: false,
              isEmailVerified: emailVerified,
            ),
            providerData: [],
          ),
        );

  @override
  Future<void> reload() async {}
}

/// Every user already has a profile document.
class _FakeFirestore extends FirebaseFirestorePlatform {
  @override
  FirebaseFirestorePlatform delegateFor({
    required FirebaseApp app,
    required String databaseId,
  }) =>
      this;

  @override
  CollectionReferencePlatform collection(String collectionPath) =>
      _FakeCollection(this, collectionPath);

  @override
  DocumentReferencePlatform doc(String documentPath) =>
      _FakeDocument(this, documentPath);
}

class _FakeCollection extends CollectionReferencePlatform {
  _FakeCollection(super.firestore, super.path);

  @override
  DocumentReferencePlatform doc([String? path]) =>
      _FakeDocument(firestore, '${this.path}/$path');
}

class _FakeDocument extends DocumentReferencePlatform {
  _FakeDocument(super.firestore, super.path);

  @override
  Future<DocumentSnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async =>
      DocumentSnapshotPlatform(
        firestore,
        path,
        {'email': _email, 'uid': 'user-1'},
        PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false),
      );
}
