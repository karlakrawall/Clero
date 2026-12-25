import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_text_field.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The fields that add a flight with its block hours to the schedule.
class BlockHoursForm extends StatefulWidget {
  const BlockHoursForm({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  State<BlockHoursForm> createState() => _BlockHoursFormState();
}

class _BlockHoursFormState extends State<BlockHoursForm> {
  final _from = _Field();
  final _to = _Field();
  final _hours = _Field();
  final _minutes = _Field();

  List<_Field> get _fields => [_from, _to, _hours, _minutes];

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  bool get _canAdd =>
      _from.text.length == 3 &&
      _to.text.length == 3 &&
      _minutes.number < 60 &&
      _hours.number * 60 + _minutes.number > 0;

  Future<void> _add() async {
    await _addEntry(
      flightId: 'X–Y',
      origin: _from.text,
      destination: _to.text,
      minutes: _hours.number * 60 + _minutes.number,
    );
    if (mounted) {
      setState(() {
        for (final field in _fields) {
          field.controller.clear();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => _FormFrame(
        onCancel: widget.onCancel,
        onAdd: _canAdd ? _add : null,
        children: [
          _pair(
            _airport('From', _from),
            _airport('To', _to),
          ),
          _pair(
            _number('Hours', _hours, isLast: false),
            _number('Minutes', _minutes, isLast: true),
          ),
          Text(
            'Minimum 3 block hours are paid per working day. Adjust your block hours as needed.',
            style: CleroText.help,
          ),
        ],
      );

  Widget _pair(Widget first, Widget second) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12.0),
          Expanded(child: second),
        ],
      );

  Widget _airport(String label, _Field field) => CleroTextField(
        label: label,
        controller: field.controller,
        focusNode: field.focusNode,
        onChanged: (_) => setState(() {}),
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.next,
        maxLength: 3,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
          TextInputFormatter.withFunction(
              (_, value) => value.copyWith(text: value.text.toUpperCase())),
        ],
      );

  Widget _number(String label, _Field field, {required bool isLast}) =>
      CleroTextField(
        label: label,
        controller: field.controller,
        focusNode: field.focusNode,
        onChanged: (_) => setState(() {}),
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        keyboardType: TextInputType.number,
        maxLength: 2,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      );
}

/// The field that adds days to the schedule, which count as [hoursPerDay].
class WorkingDaysForm extends StatefulWidget {
  const WorkingDaysForm({
    super.key,
    required this.question,
    required this.entryId,
    required this.hoursPerDay,
    required this.onCancel,
  });

  final String question;

  /// How the entry is saved, such as "Sick".
  final String entryId;
  final int hoursPerDay;
  final VoidCallback onCancel;

  @override
  State<WorkingDaysForm> createState() => _WorkingDaysFormState();
}

class _WorkingDaysFormState extends State<WorkingDaysForm> {
  final _days = _Field();

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    await _addEntry(
      flightId: widget.entryId,
      origin: widget.entryId,
      destination: '${_days.number}',
      minutes: _days.number * widget.hoursPerDay * 60,
    );
    if (mounted) {
      setState(_days.controller.clear);
    }
  }

  @override
  Widget build(BuildContext context) => _FormFrame(
        onCancel: widget.onCancel,
        onAdd: _days.number > 0 ? _add : null,
        children: [
          CleroTextField(
            label: widget.question,
            controller: _days.controller,
            focusNode: _days.focusNode,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            maxLength: 2,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ],
      );
}

/// An RGC of three days counts as 12 block hours.
const groundCourseHoursPerDay = 4;

/// Adds the usual RGC of three days to the schedule.
Future<void> addRGC() => _addEntry(
      flightId: 'RGC',
      origin: 'RGC',
      destination: '3',
      minutes: 3 * groundCourseHoursPerDay * 60,
    );

Future<void> _addEntry({
  required String flightId,
  required String origin,
  required String destination,
  required int minutes,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  String twoDigits(int number) => '$number'.padLeft(2, '0');
  return UserFlightsRecord.collection.doc().set(createUserFlightsRecordData(
        flightId: flightId,
        origin: origin,
        destination: destination,
        duration: '${twoDigits(minutes ~/ 60)}:${twoDigits(minutes % 60)}',
        returnFlightId: 'X',
        userId: currentUserUid,
        addedAt: getCurrentTimestamp,
      ));
}

class _Field {
  final controller = TextEditingController();
  final focusNode = FocusNode();

  String get text => controller.text;
  int get number => int.tryParse(text) ?? 0;

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

/// The [children] with "Cancel" and "Add" below. "Add" is grey without
/// [onAdd].
class _FormFrame extends StatelessWidget {
  const _FormFrame({
    required this.onCancel,
    required this.onAdd,
    required this.children,
  });

  final VoidCallback onCancel;
  final Future<void> Function()? onAdd;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final child in children) ...[
              child,
              const SizedBox(height: 16.0),
            ],
            Row(
              children: [
                Expanded(
                  child: CleroButton.soft(
                    text: 'Cancel',
                    onPressed: () async => onCancel(),
                    showSpinner: false,
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  flex: 2,
                  child: CleroButton(text: 'Add', onPressed: onAdd),
                ),
              ],
            ),
          ],
        ),
      );
}
