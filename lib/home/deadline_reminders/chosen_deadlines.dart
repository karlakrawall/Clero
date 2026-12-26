import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_card.dart';
import '/components/clero_switch_row.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'calculated_deadline.dart';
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
  /// By the id of the deadline. They stay in view after they are switched off,
  /// in case it was a mistake.
  final _shown = <String, ReminderMode>{};

  /// The same for the calculated deadlines, by their key.
  final _shownCalculated = <String, CalculatedDeadline>{};

  Future<void> _save(Future<void> Function() change) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change();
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
    for (final deadline in widget.deadlines) {
      final mode = deadline.reminderOf(user);
      if (mode != null) {
        _shown[deadline.reference.id] = mode;
      }
    }
    for (final deadline in CalculatedDeadline.chosenBy(user)) {
      _shownCalculated[deadline.key] = deadline;
    }
    final rows = [
      for (final deadline in widget.deadlines)
        if (_shown[deadline.reference.id] case final mode?)
          CleroSwitchRow(
            title: deadline.title,
            caption: [
              deadline.lastDay() ?? 'No new date yet',
              if (deadline.repeatsMonthly) mode.title,
            ].join(' · '),
            value: deadline.reminderOf(user) != null,
            onChanged: (isOn) =>
                _save(() => deadline.setReminder(isOn ? mode : null)),
          ),
      for (final deadline in _shownCalculated.values)
        CleroSwitchRow(
          title: deadline.name,
          // Can be more than a year ahead.
          caption: DateFormat('EEEE, d MMMM y').format(deadline.day),
          value: deadline.isChosenBy(user),
          onChanged: (isOn) => _save(() => deadline.setReminder(isOn)),
        ),
    ];
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: CleroSection(
        title: 'Your deadline reminders',
        child: CleroCard(rows: rows),
      ),
    );
  }
}
