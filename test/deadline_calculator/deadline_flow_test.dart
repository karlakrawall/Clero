import 'package:clero/components/clero_date_field.dart';
import 'package:clero/deadline_calculator/result/result_widget.dart';
import 'package:clero/nav_bar_pages/deadline_calculator/deadline_calculator_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// Drives the real calculator page: choose a request type, pick a date in the
/// date picker, press the button, and read what is handed to the result page.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
      'the picked date reaches the calculation, and cancelling keeps it',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The test font is wider than the app's, so the tab bar labels overflow.
    final reportError = FlutterError.onError!;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed')) {
        reportError(details);
      }
    };
    addTearDown(() => FlutterError.onError = reportError);

    late Map<String, String> result;
    final router = GoRouter(
      initialLocation: DeadlineCalculatorWidget.routePath,
      routes: [
        GoRoute(
          name: DeadlineCalculatorWidget.routeName,
          path: DeadlineCalculatorWidget.routePath,
          builder: (_, __) => const DeadlineCalculatorWidget(),
        ),
        GoRoute(
          name: ResultWidget.routeName,
          path: ResultWidget.routePath,
          builder: (_, state) {
            result = state.uri.queryParameters;
            return const Scaffold(body: Text('result page'));
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // The 15th cannot be read as a month, and the 5th of March can, so both
    // are checked. Next year keeps every deadline in the future.
    final year = DateTime.now().year + 1;
    Future<void> openDatePicker() async {
      final calendarIcon = find.byWidgetPredicate((w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).image?.image is AssetImage &&
          ((w.decoration! as BoxDecoration).image!.image as AssetImage)
              .assetName
              .endsWith('calendar_month.png'));
      await tester.tap(calendarIcon);
      await tester.pumpAndSettle();
    }

    Future<void> pressCalculate() async {
      await tester.tap(find.text('Calculate Deadline'));
      await tester.pumpAndSettle();
      expect(find.text('result page'), findsOneWidget);
    }

    Future<void> calculate(String typed) async {
      await openDatePicker();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, typed);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await pressCalculate();
    }

    await tester.tap(find.text('Flight Request'));
    await tester.pumpAndSettle();

    await calculate('03/15/$year');
    expect(result['selectedDate'], '15/3/$year');
    expect(result['requestDeadline'], '19.01.$year');

    router.pop();
    await tester.pumpAndSettle();
    await calculate('05/03/$year');
    expect(result['selectedDate'], '3/5/$year');
    expect(result['requestDeadline'], '19.02.$year');

    // Cancelling the date picker keeps the date chosen before. This time it is
    // opened from the empty left end of the field instead of the icon.
    router.pop();
    await tester.pumpAndSettle();
    final field = find.descendant(
        of: find.byType(CleroDateField), matching: find.byType(InkWell));
    await tester.tapAt(tester.getTopLeft(field) + const Offset(6, 32));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('3/5/$year'), findsOneWidget);
    await pressCalculate();
    expect(result['selectedDate'], '3/5/$year');
  });
}
