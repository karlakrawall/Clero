import '/backend/backend.dart';
import '/home/modal_bottom_sheet_add_recency_a220/modal_bottom_sheet_add_recency_a220_widget.dart';
import '/home/modal_bottom_sheet_add_recency_a320/modal_bottom_sheet_add_recency_a320_widget.dart';
import '/home/modal_bottom_sheet_add_recency_a330340/modal_bottom_sheet_add_recency_a330340_widget.dart';
import '/home/modal_bottom_sheet_add_recency_boeing/modal_bottom_sheet_add_recency_boeing_widget.dart';
import '/home/modal_bottom_sheet_recency_a220/modal_bottom_sheet_recency_a220_widget.dart';
import '/home/modal_bottom_sheet_recency_a320/modal_bottom_sheet_recency_a320_widget.dart';
import '/home/modal_bottom_sheet_recency_a330340/modal_bottom_sheet_recency_a330340_widget.dart';
import '/home/modal_bottom_sheet_recency_boeing/modal_bottom_sheet_recency_boeing_widget.dart';
import 'package:flutter/material.dart';

/// The aircraft types that a user can keep recent.
enum AircraftType {
  a220('Airbus 220'),
  a320('Airbus 320'),
  a330340('Airbus 330/340'),
  boeing('Boeing 777');

  const AircraftType(this.title);

  final String title;

  bool isFlownBy(UsersRecord user) => switch (this) {
        a220 => user.atA220,
        a320 => user.atA320,
        a330340 => user.atA330340,
        boeing => user.aTBeoing,
      };

  /// The day the recency ends as dd.MM.yyyy, or empty if there is none.
  String recentUntil(UsersRecord user) => switch (this) {
        a220 => user.recencyDateA220,
        a320 => user.recencyDateA320,
        a330340 => user.recencyDateA330340,
        boeing => user.recencyDateBeoing,
      };

  /// The sheet that shows the recency.
  Widget get detailsSheet => switch (this) {
        a220 => const ModalBottomSheetRecencyA220Widget(),
        a320 => const ModalBottomSheetRecencyA320Widget(),
        a330340 => const ModalBottomSheetRecencyA330340Widget(),
        boeing => const ModalBottomSheetRecencyBoeingWidget(),
      };

  /// The sheet that asks for the last landing.
  Widget get addSheet => switch (this) {
        a220 => const ModalBottomSheetAddRecencyA220Widget(),
        a320 => const ModalBottomSheetAddRecencyA320Widget(),
        a330340 => const ModalBottomSheetAddRecencyA330340Widget(),
        boeing => const ModalBottomSheetAddRecencyBoeingWidget(),
      };
}
