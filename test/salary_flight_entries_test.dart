// Flight entries stay when a user leaves the salary page, and the pay estimate
// covers every entry on the list. Firebase is faked: no real data is used.

import 'dart:async';

import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:clero/backend/backend.dart'
    show UsersRecord, createUsersRecordData;
import 'package:clero/components/clero_loader.dart';
import 'package:clero/index.dart';

const _uid = 'user-1';

void main() {
  final firestore = _FakeFirestore();
  late GoRouter router;
  late Map<String, String> result;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    FirebasePlatform.instance = _FakeCore();
    FirebaseAuthPlatform.instance = _FakeAuth();
    FirebaseFirestorePlatform.instance = firestore;
    await Firebase.initializeApp();
  });

  setUp(() {
    result = {};
    // One entry from an earlier month and one from this month.
    firestore.flights
      ..clear()
      ..addAll({
        'older': _flight('JFK', '12:00', DateTime(2026, 11, 3)),
        'newer': _flight('BKK', '10:30', DateTime(2026, 12, 20)),
      });
    auth_util.currentUser = _SignedInUser();
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData(
      createUsersRecordData(
          hourlyRateSalary: '45.67', hourlyRateVacation: '5.43'),
      UsersRecord.collection.doc(_uid),
    );
  });

  Future<void> openSalaryPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    // The test font is far wider than the app's, so shrink it to fit the page.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    GoRoute screen(String name, String path) => GoRoute(
          name: name,
          path: path,
          builder: (_, state) {
            result = state.uri.queryParameters;
            return Scaffold(body: Text('screen $name'));
          },
        );
    router = GoRouter(
      initialLocation: SalaryCalculationWidget.routePath,
      routes: [
        GoRoute(
          name: SalaryCalculationWidget.routeName,
          path: SalaryCalculationWidget.routePath,
          builder: (_, __) => const SalaryCalculationWidget(),
        ),
        screen(DashboardWidget.routeName, DashboardWidget.routePath),
        screen(DeadlineCalculatorWidget.routeName,
            DeadlineCalculatorWidget.routePath),
        screen(ProfileWidget.routeName, ProfileWidget.routePath),
        screen(ResultEarningsWidget.routeName, ResultEarningsWidget.routePath),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  for (final (tab, routeName) in [
    ('Home', DashboardWidget.routeName),
    ('Deadlines', DeadlineCalculatorWidget.routeName),
    ('Profile', ProfileWidget.routeName),
  ]) {
    testWidgets('leaving through $tab keeps the flight entries',
        (tester) async {
      await openSalaryPage(tester);
      await tapText(tester, tab);

      expect(find.text('screen $routeName'), findsOneWidget);
      expect(firestore.flights.keys, ['older', 'newer']);
    });
  }

  testWidgets('the pay estimate covers kept entries after coming back',
      (tester) async {
    await openSalaryPage(tester);
    await tapText(tester, 'Home');
    router.goNamed(SalaryCalculationWidget.routeName);
    await tester.pumpAndSettle();
    await tapText(tester, 'Calculate Earnings');

    // 22.5 hours at 45.67 for the salary and 5.43 for the vacation.
    double value(String name) => double.parse(result[name]!);
    expect(value('totalFlightHours'), 22.5);
    expect(value('salaryPerBlockHours'), closeTo(1027.575, 0.001));
    expect(value('vacationPayment'), closeTo(122.175, 0.001));
    expect(value('totalSalary'), closeTo(1149.75, 0.001));
  });

  testWidgets('the entries are listed by date without a Firestore index',
      (tester) async {
    firestore.flights['oldest'] = _flight('GRU', '11:45', DateTime(2026, 10));
    // The last one, because the airport buttons are above the list.
    double top(String text) => tester.getTopLeft(find.text(text).last).dy;

    await openSalaryPage(tester);
    expect(find.byType(CleroLoader), findsNothing);
    expect(top('GRU'), lessThan(top('JFK')));
    expect(top('JFK'), lessThan(top('BKK')));

    await tester.pumpWidget(const MaterialApp(
      home: ResultEarningsWidget(
        totalFlightHours: 34.25,
        vacationPayment: 171.25,
        totalSalary: 1883.75,
        salaryPerBlockHours: 1712.5,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CleroLoader), findsNothing);
    expect(top('ZRH – GRU'), lessThan(top('ZRH – JFK')));
    expect(top('ZRH – JFK'), lessThan(top('ZRH – BKK')));
  });

  testWidgets('Flights is selected first, and days are added on the page',
      (tester) async {
    await openSalaryPage(tester);
    expect(find.text('LAX'), findsOneWidget);

    for (final (type, id, duration) in [
      ('Ground course', 'Course', '06:00'),
      ('Sick days', 'Sick', '06:00'),
    ]) {
      firestore.flights.clear();
      await tapText(tester, type);
      expect(find.text('LAX'), findsNothing);

      // Nothing is added without a number of days.
      await tapText(tester, 'Add');
      await tester.enterText(find.byType(TextField), '0');
      await tester.pump();
      await tapText(tester, 'Add');
      expect(firestore.flights, isEmpty);

      await tester.enterText(find.byType(TextField), '2');
      await tester.pump();
      await tapText(tester, 'Add');
      final entry = firestore.flights.values.single;
      expect(entry['flight_id'], id);
      expect(entry['destination'], '2');
      expect(entry['duration'], duration);
      expect(find.text('Added'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Added'), findsNothing);
      // On the button and on the list.
      expect(find.text(type), findsNWidgets(2));
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty);
    }

    await tapText(tester, 'Cancel');
    expect(find.text('LAX'), findsOneWidget);
    expect(firestore.flights, hasLength(1));
  });

  testWidgets('the usual RGC is added with one tap', (tester) async {
    await openSalaryPage(tester);
    firestore.flights.clear();
    await tapText(tester, 'Ground course');
    await tapText(tester, 'RGC');

    final entry = firestore.flights.values.single;
    expect(entry['flight_id'], 'RGC');
    expect(entry['destination'], '3');
    expect(entry['duration'], '09:00');
    // The button says so, and a second tap in this time adds nothing.
    await tapText(tester, 'RGC added');
    expect(firestore.flights, hasLength(1));

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('RGC added'), findsNothing);
    // On the button and on the list.
    expect(find.text('RGC'), findsNWidgets(2));
    await tester.tap(find.text('RGC').first);
    await tester.pumpAndSettle();
    expect(firestore.flights, hasLength(2));
  });

  testWidgets('nothing is confirmed when adding fails', (tester) async {
    await openSalaryPage(tester);
    firestore.flights.clear();
    firestore.failsToSave = true;
    addTearDown(() => firestore.failsToSave = false);
    await tapText(tester, 'Ground course');
    await tapText(tester, 'RGC');
    expect(find.text('RGC added'), findsNothing);
    expect(find.textContaining("couldn't be added"), findsOneWidget);

    await tester.enterText(find.byType(TextField), '2');
    await tester.pump();
    await tapText(tester, 'Add');
    expect(find.text('Added'), findsNothing);
    // The number stays for the next try.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('an entry saved without a connection is confirmed',
      (tester) async {
    await openSalaryPage(tester);
    firestore.flights.clear();
    firestore.isOffline = true;
    addTearDown(() => firestore.isOffline = false);
    await tapText(tester, 'Ground course');
    await tester.tap(find.text('RGC'));
    await tester.pump();
    // Another tap while it is being saved.
    await tester.tap(find.text('RGC').first);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('RGC added'), findsOneWidget);
    expect(firestore.flights, hasLength(1));
  });

  testWidgets('an airport adds both flights and confirms it', (tester) async {
    await openSalaryPage(tester);
    firestore.flights.clear();
    await tapText(tester, 'LAX');
    expect(firestore.flights.values.map((flight) => flight['destination']),
        ['LAX', 'ZRH']);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('a flight with its block hours is added on the page',
      (tester) async {
    await openSalaryPage(tester);
    firestore.flights.clear();
    await tapText(tester, 'Block hours');
    Future<void> enter(int field, String text) async {
      await tester.enterText(find.byType(TextField).at(field), text);
      await tester.pump();
    }

    await enter(0, 'zrh');
    await enter(1, 'ham');
    await tapText(tester, 'Add');
    expect(firestore.flights, isEmpty);

    await enter(2, '1');
    await enter(3, '75');
    await tapText(tester, 'Add');
    expect(firestore.flights, isEmpty);

    await enter(3, '5');
    await tapText(tester, 'Add');
    final entry = firestore.flights.values.single;
    expect(entry['origin'], 'ZRH');
    expect(entry['destination'], 'HAM');
    expect(entry['duration'], '01:05');
  });

  testWidgets('"Delete all" still clears the list', (tester) async {
    await openSalaryPage(tester);
    expect(find.textContaining('Nothing added yet.'), findsNothing);
    await tapText(tester, 'Delete all');

    expect(firestore.flights, isEmpty);
    expect(find.text('Delete all'), findsNothing);
    expect(find.textContaining('Nothing added yet.'), findsOneWidget);
  });
}

Map<String, dynamic> _flight(String to, String duration, DateTime addedAt) => {
      'user_id': _uid,
      'flight_id': 'LX',
      'origin': 'ZRH',
      'destination': to,
      'duration': duration,
      'added_at': Timestamp.fromDate(addedAt),
    };

class _SignedInUser extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String? get uid => _uid;
}

class _FakeCore extends FirebasePlatform {
  final _app = FirebaseAppPlatform(
    defaultFirebaseAppName,
    const FirebaseOptions(
      apiKey: 'test',
      appId: 'test',
      messagingSenderId: 'test',
      projectId: 'test',
    ),
  );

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

class _FakeAuth extends FirebaseAuthPlatform {
  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    PigeonUserDetails? currentUser,
    String? languageCode,
  }) =>
      this;

  // The signed-in user is set directly in setUp.
  @override
  Stream<UserPlatform?> authStateChanges() => const Stream.empty();
}

final _metadata =
    PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false);

/// Holds the flight entries in memory and reports every change to the page.
class _FakeFirestore extends FirebaseFirestorePlatform {
  final flights = <String, Map<String, dynamic>>{};
  final changes = StreamController<void>.broadcast();
  int newIds = 0;
  bool failsToSave = false;
  bool isOffline = false;

  QuerySnapshotPlatform snapshot() => QuerySnapshotPlatform(
        [
          for (final MapEntry(:key, :value) in flights.entries)
            DocumentSnapshotPlatform(
                this, 'user_flights/$key', value, _metadata),
        ],
        [],
        SnapshotMetadataPlatform(false, false),
      );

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
  _FakeCollection(this._store, String path) : super(_store, path);

  final _FakeFirestore _store;

  @override
  Map<String, dynamic> get parameters => {'where': [], 'orderBy': []};

  @override
  DocumentReferencePlatform doc([String? path]) =>
      _FakeDocument(_store, '${this.path}/${path ?? 'new-${_store.newIds++}'}');

  @override
  QueryPlatform where(List<List<dynamic>> conditions) =>
      path == 'flight_durations'
          ? _FlightDurations(_store, '${conditions.last.last}')
          : this;

  @override
  QueryPlatform orderBy(Iterable<List<dynamic>> orders) =>
      _QueryWithoutIndex(_store);

  @override
  Future<QuerySnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async =>
      _store.snapshot();

  @override
  Stream<QuerySnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    ListenSource listenSource = ListenSource.defaultSource,
  }) =>
      Stream.multi((listener) {
        listener.add(_store.snapshot());
        final changes = _store.changes.stream
            .listen((_) => listener.add(_store.snapshot()));
        listener.onCancel = changes.cancel;
      });
}

/// The flights between Zurich and Los Angeles.
class _FlightDurations extends QueryPlatform {
  _FlightDurations(this._store, this._value) : super(_store, {});

  final _FakeFirestore _store;
  final String _value;

  // A second condition, on the destination.
  @override
  QueryPlatform where(List<List<dynamic>> conditions) =>
      _FlightDurations(_store, '${conditions.last.last}');

  @override
  Map<String, dynamic> get parameters => {'where': [], 'orderBy': []};

  @override
  Future<QuerySnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async =>
      QuerySnapshotPlatform(
        [
          DocumentSnapshotPlatform(
            _store,
            'flight_durations/$_value',
            {
              ..._flight('LAX', '11:10', DateTime(2026)),
              if (_value == 'LX41') ...{'origin': 'LAX', 'destination': 'ZRH'},
              'return_flight_id': 'LX41',
            },
            _metadata,
          ),
        ],
        [],
        SnapshotMetadataPlatform(false, false),
      );
}

/// Firestore refuses to filter and sort at once in a project without an index.
class _QueryWithoutIndex extends QueryPlatform {
  _QueryWithoutIndex(_FakeFirestore store) : super(store, {});

  @override
  Stream<QuerySnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    ListenSource listenSource = ListenSource.defaultSource,
  }) =>
      Stream.error(
        FirebaseException(plugin: 'firestore', code: 'failed-precondition'),
      );
}

class _FakeDocument extends DocumentReferencePlatform {
  _FakeDocument(this._store, String path) : super(_store, path);

  final _FakeFirestore _store;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    if (_store.failsToSave) {
      throw FirebaseException(plugin: 'firestore', code: 'permission-denied');
    }
    _store.flights[path.split('/').last] = data;
    _store.changes.add(null);
    if (_store.isOffline) {
      await Completer<void>().future;
    }
  }

  @override
  Future<void> delete() async {
    _store.flights.remove(path.split('/').last);
    _store.changes.add(null);
  }
}
