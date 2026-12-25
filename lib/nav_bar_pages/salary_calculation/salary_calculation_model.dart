import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'salary_calculation_widget.dart' show SalaryCalculationWidget;
import 'package:flutter/material.dart';

/// The kinds of working hours that can be added on the Earnings page.
enum WorkingHoursType {
  flights('Flights', 'Tap a destination to add a flight.'),
  blockHours('Block hours', 'Add your block hours.'),
  rgc('RGC', 'Add your RGC days.'),
  sickDays('Sick days', 'Add the days you were sick.');

  const WorkingHoursType(this.label, this.emptyText);

  final String label;

  /// What to do while there are no entries yet.
  final String emptyText;
}

class SalaryCalculationModel extends FlutterFlowModel<SalaryCalculationWidget> {
  ///  Local state fields for this page.

  WorkingHoursType workingHoursType = WorkingHoursType.flights;

  bool isEditingSalary = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Custom Action - sumFlightDurationsAsDouble] action in Button widget.
  double? totalFlightHours;
  // Stores action output result for [Custom Action - calculateSalaryForBlockHours] action in Button widget.
  double? salaryForBlockHours;
  // Stores action output result for [Custom Action - calculateVacationPayment] action in Button widget.
  double? vacationPayment;
  // Stores action output result for [Custom Action - calculateTotalSalary] action in Button widget.
  double? totalSalary;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
