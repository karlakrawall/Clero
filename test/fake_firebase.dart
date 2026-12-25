import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

const testEmail = 'crew@swiss.com';
const testPassword = 'correct-password';

/// Replaces Firebase with the fakes below. Call it from setUpAll.
Future<void> setUpFakeFirebase(FakeAuth auth) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  FirebasePlatform.instance = FakeCore();
  FirebaseAuthPlatform.instance = auth;
  FirebaseFirestorePlatform.instance = FakeFirestore();
  await Firebase.initializeApp();
}

const _options = FirebaseOptions(
  apiKey: 'test',
  appId: 'test',
  messagingSenderId: 'test',
  projectId: 'test',
);

class FakeCore extends FirebasePlatform {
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

/// Accepts [testEmail] with [testPassword] and rejects everything else.
class FakeAuth extends FirebaseAuthPlatform {
  bool emailVerified = true;
  int signInAttempts = 0;

  /// Verification emails sent, or the error that sending them gives.
  int emailsSent = 0;
  FirebaseAuthException? sendError;

  /// The error that reloading the user gives, for example when offline.
  FirebaseAuthException? reloadError;

  @override
  UserPlatform? currentUser;

  void reset() {
    emailVerified = true;
    signInAttempts = 0;
    emailsSent = 0;
    sendError = null;
    reloadError = null;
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
  Stream<UserPlatform?> authStateChanges() => const Stream.empty();

  @override
  Future<UserCredentialPlatform> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    signInAttempts++;
    if (email != testEmail || password != testPassword) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Wrong credentials',
      );
    }
    return _startSession();
  }

  @override
  Future<UserCredentialPlatform> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async =>
      _startSession();

  UserCredentialPlatform _startSession() {
    currentUser = _FakeUser(this);
    return _FakeCredential(auth: this, user: currentUser);
  }

  /// Signs the user in, as if they had logged in earlier.
  void signIn() => _startSession();
}

class _FakeCredential extends UserCredentialPlatform {
  _FakeCredential({required super.auth, super.user});
}

class _FakeMultiFactor extends MultiFactorPlatform {
  _FakeMultiFactor(super.auth);
}

class _FakeUser extends UserPlatform {
  _FakeUser(this._auth)
      : isEmailVerified = _auth.emailVerified,
        super(
          _auth,
          _FakeMultiFactor(_auth),
          PigeonUserDetails(
            userInfo: PigeonUserInfo(
              uid: 'user-1',
              email: testEmail,
              isAnonymous: false,
              isEmailVerified: false,
            ),
            providerData: [],
          ),
        );

  final FakeAuth _auth;

  /// As in Firebase, this changes only when the user is reloaded.
  @override
  bool isEmailVerified;

  @override
  Future<void> reload() async {
    if (_auth.reloadError != null) {
      throw _auth.reloadError!;
    }
    isEmailVerified = _auth.emailVerified;
  }

  @override
  Future<void> sendEmailVerification(
    ActionCodeSettings? actionCodeSettings,
  ) async {
    if (_auth.sendError != null) {
      throw _auth.sendError!;
    }
    _auth.emailsSent++;
  }
}

/// Every user already has a profile document. Writes only go to [updates], and
/// every query gives the [queryResults] of its collection or the [queryError].
class FakeFirestore extends FirebaseFirestorePlatform {
  static final updates = <Map<String, dynamic>>[];
  static final queryResults = <String, List<Map<String, dynamic>>>{};
  static Object? queryError;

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

  @override
  Map<String, dynamic> get parameters => {'where': [], 'orderBy': []};

  @override
  QueryPlatform where(List<List<dynamic>> conditions) => this;

  @override
  QueryPlatform orderBy(Iterable<List<dynamic>> orders) => this;

  @override
  QueryPlatform limit(int limit) => this;

  @override
  Stream<QuerySnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    ListenSource listenSource = ListenSource.defaultSource,
  }) {
    final error = FakeFirestore.queryError;
    if (error != null) {
      return Stream.error(error);
    }
    final results = FakeFirestore.queryResults[path] ?? [];
    return Stream.value(QuerySnapshotPlatform(
      [
        for (final (index, data) in results.indexed)
          DocumentSnapshotPlatform(
            firestore,
            '$path/$index',
            data,
            PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false),
          ),
      ],
      [],
      SnapshotMetadataPlatform(false, false),
    ));
  }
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
        {'email': testEmail, 'uid': 'user-1'},
        PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false),
      );

  @override
  Future<void> update(Map<FieldPath, dynamic> data) async =>
      FakeFirestore.updates.add({
        for (final MapEntry(:key, :value) in data.entries)
          key.components.join('.'): value,
      });
}
