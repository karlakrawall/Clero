// The two hourly rates are needed to calculate the earnings. Firebase is faked: no real data is used.

import 'dart:async';

import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/index.dart';
import 'package:clero/salary_calculator/hourly_rates_form.dart';
import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_firebase.dart';

void main() {
  final auth = _SignedInAuth();
  final firestore = _UserFirestore();

  setUpAll(() async {
    await setUpFakeFirebase(auth);
    FirebaseFirestorePlatform.instance = firestore;
  });

  // One test, because the app listens to the signed-in user only once.
  testWidgets('empty salary details are open and block the calculation',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    // The test font is far wider than the app's, so shrink it to fit the page.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.signIn();
    auth_util.currentUser = _SignedInUser();

    var resultsShown = 0;
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const SalaryCalculationWidget()),
      GoRoute(
        name: ResultEarningsWidget.routeName,
        path: ResultEarningsWidget.routePath,
        builder: (_, __) {
          resultsShown++;
          return const Scaffold();
        },
      ),
    ]);
    addTearDown(router.dispose);

    Finder button(String text) => find.widgetWithText(ElevatedButton, text);
    bool isEnabled(String text) =>
        tester.widget<ElevatedButton>(button(text)).enabled;
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // Both fields are open, and nothing can be calculated.
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Save your salary rate and vacation rate first.'),
        findsOneWidget);
    expect(isEnabled('Save'), isFalse);
    expect(isEnabled('Calculate Earnings'), isFalse);
    await tap(button('Calculate Earnings'));
    expect(resultsShown, 0);

    // The fields show no example numbers, and the empty list says what to add.
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.decoration?.hintText, isNull);
    }
    expect(find.textContaining('Nothing added yet.'), findsOneWidget);

    // 0 is not a salary.
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.pump();
    expect(isEnabled('Save'), isFalse);

    // One rate can be saved before the other.
    await tester.enterText(find.byType(TextFormField).first, '45,67');
    await tester.pump();
    await tap(button('Save'));
    expect(firestore.user, {'hourlyRateSalary': '45.67'});
    expect(find.text('Save your vacation rate first.'), findsOneWidget);
    expect(isEnabled('Save'), isFalse);
    expect(isEnabled('Calculate Earnings'), isFalse);
    expect(find.bySemanticsLabel('Edit salary specifications'), findsNothing);

    // A vacation rate above the salary rate is a mix-up.
    await tester.enterText(find.byType(TextFormField).last, '54.3');
    await tester.pump();
    expect(find.textContaining('Did you swap them?'), findsOneWidget);
    expect(isEnabled('Save'), isFalse);

    // With both saved, the fields make way for the preview.
    await tester.enterText(find.byType(TextFormField).last, '5.43');
    await tester.pump();
    await tap(button('Save'));
    expect(firestore.user,
        {'hourlyRateSalary': '45.67', 'hourlyRateVacation': '5.43'});
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('45.67'), findsOneWidget);
    expect(find.text('5.43'), findsOneWidget);
    expect(find.textContaining('first.'), findsNothing);
    expect(isEnabled('Calculate Earnings'), isTrue);

    // One button opens both fields with the saved rates.
    await tap(find.bySemanticsLabel('Edit salary specifications'));
    expect(find.widgetWithText(TextFormField, '45.67'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '5.43'), findsOneWidget);
    expect(isEnabled('Calculate Earnings'), isFalse);
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.pump();
    expect(isEnabled('Save'), isFalse);

    // Closing them keeps the saved rates.
    await tap(find.bySemanticsLabel('Cancel editing'));
    expect(find.text('45.67'), findsOneWidget);
    expect(isEnabled('Calculate Earnings'), isTrue);

    // Both can be changed at once.
    await tap(find.bySemanticsLabel('Edit salary specifications'));
    await tester.enterText(find.byType(TextFormField).first, '50');
    await tester.enterText(find.byType(TextFormField).last, '6.1');
    await tester.pump();
    await tap(button('Save'));
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('6.1'), findsOneWidget);

    // The info icon shows where the rates are on the payslip.
    await tap(find.bySemanticsLabel('About salary specifications'));
    expect(find.text('Ferienanteil'), findsOneWidget);
    await tap(find.bySemanticsLabel('Close'));

    await tap(button('Calculate Earnings'));
    expect(resultsShown, greaterThan(0));
  });

  test('rates can be typed with a point or a comma', () {
    String type(String keys) => keys.split('').fold(
          TextEditingValue.empty,
          (TextEditingValue value, key) {
            final text = value.text + key;
            return const HourlyRateInputFormatter().formatEditUpdate(
              value,
              TextEditingValue(
                text: text,
                selection: TextSelection.collapsed(offset: text.length),
              ),
            );
          },
        ).text;

    expect(type('45.67'), '45.67');
    expect(type('5,43'), '5.43');
    expect(type('45.678'), '45.67');
    expect(type('4500'), '450');
    expect(type('4x5'), '45');
  });
}

class _SignedInUser extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String? get uid => 'user-1';
}

class _SignedInAuth extends FakeAuth {
  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  Stream<UserPlatform?> authStateChanges() => Stream.value(this.currentUser);
}

/// Holds the user's profile in memory and reports every change to the app.
class _UserFirestore extends FakeFirestore {
  final user = <String, dynamic>{};
  final changes = StreamController<void>.broadcast();

  @override
  CollectionReferencePlatform collection(String collectionPath) =>
      _Collection(this, collectionPath);

  @override
  DocumentReferencePlatform doc(String documentPath) =>
      _UserDocument(this, documentPath);
}

final _metadata =
    PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false);

/// Has no entries, so that the page shows no flights.
class _Collection extends CollectionReferencePlatform {
  _Collection(this._store, String path) : super(_store, path);

  final _UserFirestore _store;

  @override
  Map<String, dynamic> get parameters => {'where': [], 'orderBy': []};

  @override
  DocumentReferencePlatform doc([String? path]) =>
      _UserDocument(_store, '${this.path}/$path');

  @override
  QueryPlatform where(List<List<dynamic>> conditions) => this;

  @override
  Stream<QuerySnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    ListenSource listenSource = ListenSource.defaultSource,
  }) =>
      Stream.value(QuerySnapshotPlatform(
        [],
        [],
        SnapshotMetadataPlatform(false, false),
      ));
}

class _UserDocument extends DocumentReferencePlatform {
  _UserDocument(this._store, String path) : super(_store, path);

  final _UserFirestore _store;

  @override
  Stream<DocumentSnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    ListenSource listenSource = ListenSource.defaultSource,
  }) =>
      Stream.multi((listener) {
        void send() => listener.add(DocumentSnapshotPlatform(
            _store, path, Map.of(_store.user), _metadata));
        send();
        final changes = _store.changes.stream.listen((_) => send());
        listener.onCancel = changes.cancel;
      });

  @override
  Future<void> update(Map<FieldPath, dynamic> data) async {
    for (final MapEntry(:key, :value) in data.entries) {
      _store.user[key.components.join('.')] = value;
    }
    _store.changes.add(null);
  }
}
