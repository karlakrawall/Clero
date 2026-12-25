import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_card.dart';
import '/components/clero_switch_row.dart';
import 'package:flutter/material.dart';
import 'deadline_reminder.dart';

/// The deadlines the user gets notified about, each with a switch to undo it.
class ChosenDeadlines extends StatefulWidget {
  const ChosenDeadlines({super.key, required this.deadlines});

  /// All shared deadlines.
  final List<DeadlinesRecord> deadlines;

  @override
  State<ChosenDeadlines> createState() => _ChosenDeadlinesState();
}

class _ChosenDeadlinesState extends State<ChosenDeadlines> {
  /// Stay in view after they are switched off, in case it was a mistake.
  final _shown = <String>{};

  Future<void> _choose(DeadlinesRecord deadline, bool isChosen) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await deadline.choose(isChosen);
    } catch (e) {
      debugPrint('Saving the reminder failed: $e');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('This couldn’t be saved. Please try again.'),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUserDocument;
    _shown.addAll([...?user?.notifyDeadlines]);
    final deadlines = [
      for (final deadline in widget.deadlines)
        if (_shown.contains(deadline.reference.id)) deadline,
    ];
    if (deadlines.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: CleroSection(
        title: 'Your deadline reminders',
        child: CleroCard(
          rows: [
            for (final deadline in deadlines)
              CleroSwitchRow(
                title: deadline.title,
                caption: deadline.lastDay() ?? 'No new date yet',
                value: deadline.isChosenBy(user),
                onChanged: (isChosen) => _choose(deadline, isChosen),
              ),
          ],
        ),
      ),
    );
  }
}
