import 'package:clero/components/clero_date_field.dart';
import 'package:clero/home/modal_bottom_sheet_add_medical_date/modal_bottom_sheet_add_medical_date_widget.dart';
import 'package:clero/profile/modal_bottom_sheet_get_vacation_entitlement/modal_bottom_sheet_get_vacation_entitlement_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cancelling the calendar of a form must keep the date chosen before.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> checkFields(WidgetTester tester, Widget form, int count) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: form)));
    await tester.pumpAndSettle();

    Future<void> openCalendar(int index) async {
      await tester.tap(find.descendant(
        of: find.byType(CleroDateField).at(index),
        matching: find.byType(InkWell),
      ));
      await tester.pumpAndSettle();
    }

    String shownDate(int index) => tester
        .widget<Text>(find
            .descendant(
              of: find.byType(CleroDateField).at(index),
              matching: find.byType(Text),
            )
            .last)
        .data!;

    for (var i = 0; i < count; i++) {
      await openCalendar(i);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(shownDate(i), '');

      await openCalendar(i);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '03/15/2020');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(shownDate(i), '15/3/2020');

      await openCalendar(i);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(shownDate(i), '15/3/2020');
    }
  }

  testWidgets('medical date', (tester) async {
    await checkFields(tester, const ModalBottomSheetAddMedicalDateWidget(), 1);
  });

  testWidgets('vacation calculator', (tester) async {
    await checkFields(
        tester, const ModalBottomSheetGetVacationEntitlementWidget(), 2);
  });
}
