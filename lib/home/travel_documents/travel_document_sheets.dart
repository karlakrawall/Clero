import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_date_field.dart';
import '/components/clero_expiry_sheet.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'travel_document.dart';

/// Shows until when the passport or visa is valid.
class TravelDocumentSheet extends StatelessWidget {
  const TravelDocumentSheet({super.key, required this.document});

  final TravelDocument document;

  @override
  Widget build(BuildContext context) => AuthUserStreamWidget(
        builder: (context) {
          final validUntil = document.validUntil(currentUserDocument);
          return CleroExpirySheet(
            title: document.title,
            status: functions.getDocumentStatusText(validUntil),
            date: validUntil,
            rows: [
              CleroDetailRow(
                'Valid until',
                validUntil,
                icon: Icons.hourglass_empty_rounded,
              ),
            ],
            updateText: 'Update ${document.title}',
            updateSheet: AddTravelDocumentSheet(document: document),
          );
        },
      );
}

/// Asks for the expiry date of the passport or visa.
class AddTravelDocumentSheet extends StatefulWidget {
  const AddTravelDocumentSheet({super.key, required this.document});

  final TravelDocument document;

  @override
  State<AddTravelDocumentSheet> createState() => _AddTravelDocumentSheetState();
}

class _AddTravelDocumentSheetState extends State<AddTravelDocumentSheet> {
  DateTime? _date;

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.badge_rounded,
        title:
            'Until when is your ${widget.document.title.toLowerCase()} valid?',
        button: CleroButton(text: 'Save', onPressed: _save),
        children: [CleroDateField(date: _date, onPick: _pickDate)],
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showCleroDatePicker(
      context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 20, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    final date = _date;
    if (date == null) {
      unawaited(_pickDate());
      return;
    }
    await currentUserReference!.update(
      widget.document.toUserData(DateFormat('dd.MM.yyyy').format(date)),
    );
    if (mounted) {
      Navigator.pop(context);
    }
  }
}
