import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/components/clero_button.dart';
import '/components/clero_card.dart';
import '/components/clero_date_field.dart';
import '/components/clero_expiry_sheet.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'travel_document.dart';

/// Shows until when the passport or US visa is valid and when to renew it.
class TravelDocumentSheet extends StatelessWidget {
  const TravelDocumentSheet({super.key, required this.document});

  final TravelDocument document;

  @override
  Widget build(BuildContext context) => AuthUserStreamWidget(
        builder: (context) {
          final validUntil = document.validUntil(currentUserDocument);
          final renewBy = TravelDocument.renewBy(validUntil);
          return CleroExpirySheet(
            title: document.title,
            status: functions.getDocumentStatusText(renewBy),
            date: renewBy,
            rows: [
              CleroDetailRow(
                'Valid until',
                validUntil,
                icon: Icons.hourglass_empty_rounded,
              ),
              CleroDetailRow(
                'Renew by',
                renewBy,
                icon: Icons.date_range_outlined,
              ),
            ],
            note: _RenewalNote(document: document, validUntil: validUntil),
            updateText: 'Update ${document.title}',
            updateSheet: AddTravelDocumentSheet(document: document),
          );
        },
      );
}

/// Explains the renewal rule and counts the days until the document expires.
class _RenewalNote extends StatelessWidget {
  const _RenewalNote({required this.document, required this.validUntil});

  final TravelDocument document;
  final String validUntil;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: CleroColors.violetTint,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(document.renewalRule, style: CleroText.help),
            const SizedBox(height: 12.0),
            Text.rich(
              TextSpan(
                text: 'Your ${document.nameInSentence} expires ',
                style: CleroText.bodySemiBold,
                children: [
                  TextSpan(
                    text: TravelDocument.expiresIn(validUntil),
                    style:
                        CleroText.bodyBold.copyWith(color: CleroColors.violet),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Asks for the expiry date of the passport or US visa.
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
        title: 'Until when is your ${widget.document.nameInSentence} valid?',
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
