import 'dart:async';

import 'package:clero/backend/push_notifications/push_notifications.dart';
import 'package:clero/profile/notification_setting/notification_setting_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeMessaging extends Fake implements FirebaseMessaging {
  /// What the user answers when asked for permission.
  AuthorizationStatus answer = AuthorizationStatus.authorized;
  AuthorizationStatus status = AuthorizationStatus.notDetermined;
  int permissionRequests = 0;
  String token = 'token-1';
  int tokensDeleted = 0;
  int appleTokenAfter = 0;
  final refreshes = StreamController<String>.broadcast();

  NotificationSettings get _settings => NotificationSettings(
        alert: AppleNotificationSetting.enabled,
        announcement: AppleNotificationSetting.disabled,
        authorizationStatus: status,
        badge: AppleNotificationSetting.enabled,
        carPlay: AppleNotificationSetting.disabled,
        lockScreen: AppleNotificationSetting.enabled,
        notificationCenter: AppleNotificationSetting.enabled,
        showPreviews: AppleShowPreviewSetting.always,
        timeSensitive: AppleNotificationSetting.disabled,
        criticalAlert: AppleNotificationSetting.disabled,
        sound: AppleNotificationSetting.enabled,
      );

  @override
  Stream<String> get onTokenRefresh => refreshes.stream;

  @override
  Future<NotificationSettings> getNotificationSettings() async => _settings;

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    permissionRequests++;
    status = answer;
    return _settings;
  }

  @override
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {}

  @override
  Future<String?> getAPNSToken() async =>
      appleTokenAfter-- > 0 ? null : 'apple-token';

  @override
  Future<String?> getToken({String? vapidKey}) async => token;

  @override
  Future<void> deleteToken() async => tokensDeleted++;
}

class _FakeStore implements TokenStore {
  final saved = <String>{};
  bool offline = false;

  @override
  Future<void> save(String uid, String token) async {
    if (offline) {
      throw Exception('offline');
    }
    saved.add('$uid/$token');
  }

  @override
  Future<void> remove(String uid, String token) {
    if (offline) {
      return Completer<void>().future;
    }
    saved.remove('$uid/$token');
    return Future.value();
  }
}

void main() {
  late _FakeMessaging messaging;
  late _FakeStore store;
  late PushNotifications push;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    messaging = _FakeMessaging();
    store = _FakeStore();
    push = PushNotifications(
      messaging,
      store,
      retryDelay: Duration.zero,
      cleanUpTimeout: const Duration(milliseconds: 10),
    );
  });

  test('are not offered unless the build asks for them', () {
    expect(pushNotificationsAvailable, isFalse);
    expect(pushNotifications, isNull);
  });

  test('a user who never turned them on is not asked or registered', () async {
    await push.resume('a');
    expect(messaging.permissionRequests, 0);
    expect(store.saved, isEmpty);
  });

  test('turning them on registers the phone', () async {
    expect(await push.turnOn('a'), isTrue);
    expect(store.saved, {'a/token-1'});
    expect(await push.isOn('a'), isTrue);
    expect(await push.isOn('b'), isFalse);
  });

  test('refusing permission registers nothing', () async {
    messaging.answer = AuthorizationStatus.denied;
    expect(await push.turnOn('a'), isFalse);
    expect(store.saved, isEmpty);
    expect(await push.isOn('a'), isFalse);
  });

  test('on an iPhone it waits for the Apple token', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    messaging.appleTokenAfter = 3;
    expect(await push.turnOn('a'), isTrue);

    messaging.appleTokenAfter = 100;
    await expectLater(push.turnOn('b'), throwsStateError);
    expect(await push.isOn('b'), isFalse);
  });

  testWidgets('they turn on when the user allowed them in the settings',
      (tester) async {
    Future<void> comeBack() async {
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
    }

    messaging.status = AuthorizationStatus.denied;
    push.turnOnWhenAllowed('a');
    await comeBack();
    expect(store.saved, isEmpty);

    push.turnOnWhenAllowed('a');
    messaging.status = AuthorizationStatus.authorized;
    await comeBack();
    expect(store.saved, {'a/token-1'});
  });

  test('turning them off removes the phone', () async {
    await push.turnOn('a');
    await push.turnOff('a');
    expect(store.saved, isEmpty);
    expect(messaging.tokensDeleted, 1);
    expect(await push.isOn('a'), isFalse);
  });

  test('logging out removes the phone and logging in restores it', () async {
    await push.turnOn('a');
    await push.unregister('a');
    expect(store.saved, isEmpty);
    expect(messaging.tokensDeleted, 1);

    await push.resume('b');
    expect(store.saved, isEmpty);

    messaging.token = 'token-2';
    await push.resume('a');
    expect(store.saved, {'a/token-2'});
  });

  test('logging out works offline', () async {
    await push.turnOn('a');
    store.offline = true;
    await push.unregister('a');
  });

  test('a new token replaces the old one', () async {
    await push.turnOn('a');
    messaging.token = 'token-2';
    await push.resume('a');
    expect(store.saved, {'a/token-2'});
  });

  group('the switch', () {
    Future<void> show(WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NotificationSettingWidget(notifications: push, uid: 'a'),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    bool isOn(WidgetTester tester) =>
        tester.widget<Switch>(find.byType(Switch)).value;

    testWidgets('starts off, and turns on and off', (tester) async {
      await show(tester);
      expect(isOn(tester), isFalse);
      expect(messaging.permissionRequests, 0);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(isOn(tester), isTrue);
      expect(store.saved, {'a/token-1'});

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(isOn(tester), isFalse);
      expect(store.saved, isEmpty);
    });

    testWidgets('does not slide to on when the page opens', (tester) async {
      Future<void> expectSteady() async {
        // Off or not loaded yet, then on without anything in between.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: NotificationSettingWidget(notifications: push, uid: 'a'),
          ),
        ));
        for (var frame = 0; frame < 5 && !isOn(tester); frame++) {
          await tester.pump();
        }
        expect(isOn(tester), isTrue);
        expect(tester.hasRunningAnimations, isFalse);
      }

      SharedPreferences.setMockInitialValues({
        'push_notifications_user': 'a',
        'push_notifications_token': 'token-1',
      });
      messaging.status = AuthorizationStatus.authorized;
      await expectSteady();
      expect(push.wasOn('a'), isTrue);
      expect(push.wasOn('b'), isNull);

      // From then on, it is on from the first frame.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NotificationSettingWidget(notifications: push, uid: 'a'),
        ),
      ));
      expect(isOn(tester), isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('opening the page never turns it on', (tester) async {
      await push.turnOn('a');
      await push.turnOff('a');
      messaging.permissionRequests = 0;
      await show(tester);
      await tester.pumpWidget(const SizedBox());
      await show(tester);
      expect(isOn(tester), isFalse);
      expect(messaging.permissionRequests, 0);
      expect(store.saved, isEmpty);
    });

    testWidgets('goes back off when notifications are blocked', (tester) async {
      messaging.answer = AuthorizationStatus.denied;
      await show(tester);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();
      expect(isOn(tester), isFalse);
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);
    });

    testWidgets('goes back off when registration fails', (tester) async {
      store.offline = true;
      await show(tester);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();
      expect(isOn(tester), isFalse);
      expect(find.textContaining('couldn\'t be turned on'), findsOneWidget);
    });
  });
}
