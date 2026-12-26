import 'package:flutter/material.dart';

/// Whether [write] worked. Without a connection, Firestore keeps the entry on
/// the device and only finishes once it is online again, so a write that takes
/// long counts as saved: the entry is on the list already.
Future<bool> isEntrySaved(Future<void> write) async {
  try {
    // Without its value, which onTimeout could not return.
    await write
        .then<void>((_) {})
        .timeout(const Duration(seconds: 2), onTimeout: () {});
    return true;
  } catch (e) {
    debugPrint('Adding the entry failed: $e');
    return false;
  }
}

/// How long a button says that the entry was added.
const entryAddedDuration = Duration(seconds: 2);

void showEntryNotAdded(BuildContext context) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(const SnackBar(
    content:
        Text('This couldn\'t be added. Check your connection and try again.'),
  ));
