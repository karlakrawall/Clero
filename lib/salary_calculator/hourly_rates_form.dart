import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/clero_button.dart';
import '/components/clero_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const salaryRateName = 'Hourly Rate – Salary';
const vacationRateName = 'Hourly Rate – Vacation';

/// Whether an hourly rate can be used to calculate the earnings. The rates are
/// saved as text, and 0 counts as not filled in.
bool isHourlyRateFilledIn(String? rate) =>
    (double.tryParse(rate ?? '') ?? 0.0) > 0.0;

/// The fields for the two hourly rates on the payslip. A rate that is not
/// filled in yet is empty.
class HourlyRatesForm extends StatefulWidget {
  const HourlyRatesForm({
    super.key,
    required this.salaryRate,
    required this.vacationRate,
    required this.onSaved,
  });

  final String salaryRate;
  final String vacationRate;
  final VoidCallback onSaved;

  @override
  State<HourlyRatesForm> createState() => _HourlyRatesFormState();
}

class _HourlyRatesFormState extends State<HourlyRatesForm> {
  late final _salary = TextEditingController(text: widget.salaryRate);
  final _salaryFocus = FocusNode();
  late final _vacation = TextEditingController(text: widget.vacationRate);
  final _vacationFocus = FocusNode();

  @override
  void dispose() {
    _salary.dispose();
    _salaryFocus.dispose();
    _vacation.dispose();
    _vacationFocus.dispose();
    super.dispose();
  }

  /// The vacation rate is a share of the salary rate, so it is always lower.
  bool get _isSwapped =>
      isHourlyRateFilledIn(_salary.text) &&
      isHourlyRateFilledIn(_vacation.text) &&
      double.parse(_vacation.text) >= double.parse(_salary.text);

  /// One rate can be saved before the other is known, but a saved rate can't
  /// be emptied.
  bool get _canSave {
    bool isAllowed(String text, String saved) =>
        isHourlyRateFilledIn(text) || (text.isEmpty && saved.isEmpty);
    final isUnchanged = _salary.text == widget.salaryRate &&
        _vacation.text == widget.vacationRate;
    final isComplete =
        widget.salaryRate.isNotEmpty && widget.vacationRate.isNotEmpty;
    return isAllowed(_salary.text, widget.salaryRate) &&
        isAllowed(_vacation.text, widget.vacationRate) &&
        !_isSwapped &&
        (!isUnchanged || isComplete);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await currentUserReference!.update(createUsersRecordData(
      hourlyRateSalary: _salary.text.isEmpty ? null : _salary.text,
      hourlyRateVacation: _vacation.text.isEmpty ? null : _vacation.text,
    ));
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(salaryRateName, _salary, _salaryFocus),
          const SizedBox(height: 16.0),
          _field(
            vacationRateName,
            _vacation,
            _vacationFocus,
            error: _isSwapped
                ? 'This must be lower than the salary rate. Did you swap them?'
                : null,
          ),
          const SizedBox(height: 16.0),
          CleroButton(text: 'Save', onPressed: _canSave ? _save : null),
        ],
      );

  Widget _field(
    String name,
    TextEditingController controller,
    FocusNode focusNode, {
    String? error,
  }) =>
      CleroTextField(
        label: '$name in CHF',
        controller: controller,
        focusNode: focusNode,
        error: error,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.done,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: const [HourlyRateInputFormatter()],
      );
}

/// Accepts amounts such as "45.67". A comma becomes a point.
class HourlyRateInputFormatter extends TextInputFormatter {
  const HourlyRateInputFormatter();

  static final _rate = RegExp(r'^\d{0,3}(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '.');
    return _rate.hasMatch(text) ? newValue.copyWith(text: text) : oldValue;
  }
}
