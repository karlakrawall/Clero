import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_sheet.dart';
import '/components/clero_text_link.dart';
import '/profile/modal_bottom_sheet_get_vacation_entitlement/modal_bottom_sheet_get_vacation_entitlement_widget.dart';
import '/salary_calculator/salary_fields.dart';
import 'package:flutter/material.dart';

/// The open fields on the Earnings page for the salary details that the user
/// has not filled in yet.
class SalaryDetailsForm extends StatefulWidget {
  const SalaryDetailsForm({
    super.key,
    required this.needsBaseSalary,
    required this.needsVacation,
  });

  final bool needsBaseSalary;
  final bool needsVacation;

  @override
  State<SalaryDetailsForm> createState() => _SalaryDetailsFormState();
}

class _SalaryDetailsFormState extends State<SalaryDetailsForm> {
  final _baseSalary = TextEditingController();
  final _baseSalaryFocus = FocusNode();
  final _vacation = TextEditingController();
  final _vacationFocus = FocusNode();

  @override
  void didUpdateWidget(SalaryDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A value that is saved now must not come back if its field opens again.
    if (!widget.needsBaseSalary) {
      _baseSalary.clear();
    }
    if (!widget.needsVacation) {
      _vacation.clear();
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

  bool get _hasBaseSalary =>
      widget.needsBaseSalary && isSalaryValueFilledIn(_baseSalary.text);

  bool get _hasVacation =>
      widget.needsVacation && isSalaryValueFilledIn(_vacation.text);

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await currentUserReference!.update(createUsersRecordData(
      baseSalary: _hasBaseSalary ? _baseSalary.text : null,
      vacationeEntitlement: _hasVacation ? _vacation.text : null,
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.needsBaseSalary) ...[
              BaseSalaryField(
                label: 'Base Salary in CHF',
                controller: _baseSalary,
                focusNode: _baseSalaryFocus,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16.0),
            ],
            if (widget.needsVacation) ...[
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
            ],
            CleroButton(
              text: 'Save',
              onPressed: _hasBaseSalary || _hasVacation ? _save : null,
            ),
          ],
        ),
      );
}
