import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether this build offers push notifications at all. It is off unless the
/// app is built with `--dart-define=PUSH_NOTIFICATIONS=true`, which only the
/// staging app does for now.
const pushNotificationsAvailable = bool.fromEnvironment('PUSH_NOTIFICATIONS');

/// Null when this build does not offer push notifications.
final PushNotifications? pushNotifications =
    pushNotificationsAvailable && !kIsWeb
        ? PushNotifications(FirebaseMessaging.instance, FirestoreTokenStore())
        : null;

/// Where the addresses (tokens) of a user's phones are kept.
abstract class TokenStore {
  Future<void> save(String uid, String token);
  Future<void> remove(String uid, String token);
}

/// Keeps them in `users/{uid}/fcm_tokens`, with FlutterFlow's field names.
class FirestoreTokenStore implements TokenStore {
  DocumentReference<Map<String, dynamic>> _doc(String uid, String token) =>
      FirebaseFirestore.instance.doc('users/$uid/fcm_tokens/$token');

  @override
  Future<void> save(String uid, String token) => _doc(uid, token).set({
        'fcm_token': token,
        'device_type':
            defaultTargetPlatform == TargetPlatform.iOS ? 'iOS' : 'Android',
        'created_at': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> remove(String uid, String token) => _doc(uid, token).delete();
}

/// Registers this phone for push notifications, but only for users who turn
/// them on. Nothing in the app sends a notification.
class PushNotifications {
  PushNotifications(
    this._messaging,
    this._store, {
    this.retryDelay = const Duration(seconds: 1),
    this.cleanUpTimeout = const Duration(seconds: 3),
  });

  final FirebaseMessaging _messaging;
  final TokenStore _store;
  final Duration retryDelay;
  final Duration cleanUpTimeout;

  // The user who turned notifications on, kept while they are logged out.
  static const _userKey = 'push_notifications_user';
  // The token that is saved for that user, absent while they are logged out.
  static const _tokenKey = 'push_notifications_token';

  /// Follows logins and token changes. Call once when the app starts.
  void start(Stream<User?> authChanges) {
    String? uid;
    authChanges.listen((user) {
      uid = user?.uid;
      if (user != null) {
        unawaited(resume(user.uid));
      }
    });
    _messaging.onTokenRefresh.listen(
      (_) {
        final current = uid;
        if (current != null) {
          unawaited(resume(current));
        }
      },
      onError: (Object e) => debugPrint('Push token refresh failed: $e'),
    );
  }

  /// Registers this phone again if [uid] turned notifications on earlier.
  Future<void> resume(String uid) async {
    try {
      if (await isOn(uid)) {
        await _register(uid);
      }
    } catch (e) {
      debugPrint('Push registration failed: $e');
    }
  }

  // What isOn, turnOn or turnOff found last, and for which user.
  final _lastKnown = ValueNotifier<(String uid, bool isOn)?>(null);

  /// Tells when [wasOn] may have changed.
  Listenable get changes => _lastKnown;

  /// The last answer of [isOn] for [uid], to show it right away. Null if it has
  /// not been read since the app started.
  bool? wasOn(String uid) => switch (_lastKnown.value) {
        (final user, final isOn) when user == uid => isOn,
        _ => null,
      };

  Future<bool> isOn(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final isOn = prefs.getString(_userKey) == uid &&
        _isAllowed(await _messaging.getNotificationSettings());
    _lastKnown.value = (uid, isOn);
    return isOn;
  }

  /// Asks for permission and registers this phone. Returns false when the
  /// user does not allow notifications.
  Future<bool> turnOn(String uid) async {
    if (!_isAllowed(await _messaging.requestPermission())) {
      return false;
    }
    await _register(uid);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, uid);
    _lastKnown.value = (uid, true);
    return true;
  }

  AppLifecycleListener? _returnFromSettings;

  /// Waits until the user comes back from the settings of the phone, and turns
  /// notifications on if they allowed them there.
  void turnOnWhenAllowed(String uid) {
    _returnFromSettings?.dispose();
    _returnFromSettings = AppLifecycleListener(
      onResume: () async {
        _returnFromSettings?.dispose();
        _returnFromSettings = null;
        try {
          if (_isAllowed(await _messaging.getNotificationSettings())) {
            await turnOn(uid);
          }
        } catch (e) {
          debugPrint('Push registration failed: $e');
        }
      },
    );
  }

  Future<void> turnOff(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    _lastKnown.value = (uid, false);
    await unregister(uid);
  }

  /// Makes this phone unreachable, for example at logout, so that the next
  /// person who logs in does not get [uid]'s notifications. Never throws or
  /// waits long, because logging out must also work offline.
  Future<void> unregister(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) {
      return;
    }
    await prefs.remove(_tokenKey);
    await Future.wait([
      _tryCleanUp(() => _store.remove(uid, token)),
      _tryCleanUp(_messaging.deleteToken),
    ]);
  }

  Future<void> _tryCleanUp(Future<void> Function() action) async {
    try {
      await action().timeout(cleanUpTimeout);
    } catch (e) {
      debugPrint('Push clean-up failed: $e');
    }
  }

  Future<void> _register(String uid) async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    await _waitForAppleToken();
    final token = await _messaging.getToken();
    if (token == null) {
      throw StateError('Firebase gave no push token.');
    }
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getString(_tokenKey);
    if (previous == token) {
      return;
    }
    // Without a connection, Firestore waits forever.
    await _store.save(uid, token).timeout(const Duration(seconds: 10));
    await prefs.setString(_tokenKey, token);
    if (previous != null) {
      await _tryCleanUp(() => _store.remove(uid, previous));
    }
  }

  /// On an iPhone, Firebase can only give a token once Apple has given one,
  /// which can take a few seconds after the user allows notifications.
  Future<void> _waitForAppleToken() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    for (var attempt = 0; attempt < 10; attempt++) {
      if (await _messaging.getAPNSToken() != null) {
        return;
      }
      await Future<void>.delayed(retryDelay);
    }
    throw StateError('Apple gave no push token.');
  }

  static bool _isAllowed(NotificationSettings settings) =>
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;
}
