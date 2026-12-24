import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import 'package:flutter/material.dart';
import 'clero_notification.dart';
import 'seen_notifications.dart';

/// Rebuilds when the notifications of the user change, when some of them are
/// seen, and when the app comes back to the front, maybe on another day.
class NotificationsBuilder extends StatefulWidget {
  const NotificationsBuilder({super.key, required this.builder});

  /// [seen] is null until it is loaded. [isComplete] is false while the shared
  /// deadlines are still loading.
  final Widget Function(
    BuildContext context,
    List<CleroNotification> notifications, {
    required Set<String>? seen,
    required bool isComplete,
  }) builder;

  @override
  State<NotificationsBuilder> createState() => _NotificationsBuilderState();
}

class _NotificationsBuilderState extends State<NotificationsBuilder> {
  late Stream<List<DeadlinesRecord>> _deadlines;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _deadlines = _queryDeadlines();
    _lifecycle = AppLifecycleListener(
      onResume: () => setState(() => _deadlines = _queryDeadlines()),
    );
    SeenNotifications.instance.load(currentUserUid);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Unlike the query on Home, this includes a deadline on its last day, and it
  /// reports errors instead of never answering.
  Stream<List<DeadlinesRecord>> _queryDeadlines() {
    final now = DateTime.now();
    return DeadlinesRecord.collection
        .where(
          'deadline',
          isGreaterThanOrEqualTo: DateTime(now.year, now.month, now.day),
        )
        .orderBy('deadline')
        .limit(10)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(DeadlinesRecord.fromSnapshot).toList(),
        );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: _deadlines,
        builder: (context, deadlines) => AuthUserStreamWidget(
          builder: (context) => ListenableBuilder(
            listenable: SeenNotifications.instance,
            builder: (context, _) => widget.builder(
              context,
              notificationsFor(currentUserDocument, deadlines.data ?? []),
              seen: SeenNotifications.instance.keysOf(currentUserUid),
              isComplete: deadlines.hasData || deadlines.hasError,
            ),
          ),
        ),
      );
}
