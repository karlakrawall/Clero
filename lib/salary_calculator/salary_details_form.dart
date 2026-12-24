import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_link.dart';
import '/profile/modal_bottom_sheet_get_vacation_entitlement/modal_bottom_sheet_get_vacation_entitlement_widget.dart';
import '/salary_calculator/salary_fields.dart';
import 'package:flutter/material.dart';

/// The open base salary and vacation entitlement fields on the Earnings page.
/// A value that is not filled in yet is null.
class SalaryDetailsForm extends StatefulWidget {
  const SalaryDetailsForm({
    super.key,
    required this.baseSalary,
    required this.vacation,
    required this.onSaved,
  });

  final String? baseSalary;
  final String? vacation;
  final VoidCallback onSaved;

  @override
  State<SalaryDetailsForm> createState() => _SalaryDetailsFormState();
}

class _SalaryDetailsFormState extends State<SalaryDetailsForm> {
  late final _baseSalary = TextEditingController(text: widget.baseSalary);
  final _baseSalaryFocus = FocusNode();
  late final _vacation = TextEditingController(text: widget.vacation);
  final _vacationFocus = FocusNode();

  @override
  void didUpdateWidget(SalaryDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The calculator saves the vacation entitlement while the form is open.
    if (widget.vacation != oldWidget.vacation &&
        widget.vacation != _vacation.text) {
      _vacation.text = widget.vacation ?? '';
    }
  }

  @override
  void dispose() {
    _baseSalary.dispose();
    _baseSalaryFocus.dispose();
    _vacation.dispose();
    _vacationFocus.dispose();
    super.dispose();
  }

  /// One value can be saved before the other is known, but a saved value can't
  /// be emptied.
  bool get _canSave {
    bool isAllowed(String text, String? saved) =>
        isSalaryValueFilledIn(text) || (text.isEmpty && saved == null);
    final isUnchanged = _baseSalary.text == (widget.baseSalary ?? '') &&
        _vacation.text == (widget.vacation ?? '');
    final isComplete = widget.baseSalary != null && widget.vacation != null;
    return isAllowed(_baseSalary.text, widget.baseSalary) &&
        isAllowed(_vacation.text, widget.vacation) &&
        (!isUnchanged || isComplete);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await currentUserReference!.update(createUsersRecordData(
      baseSalary: _baseSalary.text.isEmpty ? null : _baseSalary.text,
      vacationeEntitlement: _vacation.text.isEmpty ? null : _vacation.text,
    ));
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseSalaryField(
              label: 'Base Salary in CHF',
              controller: _baseSalary,
              focusNode: _baseSalaryFocus,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16.0),
            VacationEntitlementField(
              controller: _vacation,
              focusNode: _vacationFocus,
              onChanged: (_) => setState(() {}),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CleroTextLink(
                text: 'Need help? Use the ',
                link: 'calculator',
                textAfter: '.',
                onTap: () => showCleroSheet(
                  context,
                  const ModalBottomSheetGetVacationEntitlementWidget(),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            CleroButton(
              text: 'Save',
              onPressed: _canSave ? _save : null,
            ),
          ],
        ),
      );
}
