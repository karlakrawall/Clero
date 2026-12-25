import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on this phone which notifications each user has seen.
class SeenNotifications extends ChangeNotifier {
  SeenNotifications._();

  static final instance = SeenNotifications._();

  String? _uid;
  Set<String> _keys = {};

  static String _prefsKey(String uid) => 'seenNotifications_$uid';

  /// The keys that [uid] has seen, or null until [load] is done.
  Set<String>? keysOf(String uid) => _uid == uid ? _keys : null;

  Future<void> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    _keys = {...?prefs.getStringList(_prefsKey(uid))};
    _uid = uid;
    notifyListeners();
  }

  /// Replaces what [uid] has seen, so that old keys don't pile up.
  Future<void> save(String uid, Set<String> keys) async {
    if (_uid == uid && setEquals(_keys, keys)) {
      return;
    }
    _uid = uid;
    _keys = keys;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey(uid), keys.toList());
  }
}
