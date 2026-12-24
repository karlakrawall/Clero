import 'package:clero/components/clero_nav_bar.dart';
import 'package:clero/components/clero_sheet.dart';
import 'package:clero/components/clero_tab_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

const _phone = Size(390, 844);
const _phoneOnItsSide = Size(844, 390);
const _tablet = Size(820, 1180);
const _tabletOnItsSide = Size(1180, 820);
const _halfOfTablet = Size(590, 820);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  void resize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Widget page({double sideBySideFrom = 720.0}) => MaterialApp(
        home: CleroTabPage(
          tab: CleroTab.home,
          sideBySideFrom: sideBySideFrom,
          sections: const [Text('first')],
          sideSections: const [TextField()],
        ),
      );

  bool isSideBySide(WidgetTester tester) =>
      tester.getTopLeft(find.byType(TextField)).dx >
      tester.getTopRight(find.text('first')).dx;

  for (final (name, size, expected) in [
    ('phone', _phone, false),
    ('phone on its side', _phoneOnItsSide, false),
    ('tablet', _tablet, true),
    ('tablet on its side', _tabletOnItsSide, true),
    ('half of a tablet', _halfOfTablet, false),
  ]) {
    testWidgets('$name: ${expected ? 'two columns' : 'one column'}',
        (tester) async {
      resize(tester, size);
      await tester.pumpWidget(page());
      expect(isSideBySide(tester), expected);
    });
  }

  testWidgets('tablet: the button is below both columns', (tester) async {
    resize(tester, _tabletOnItsSide);
    await tester.pumpWidget(const MaterialApp(
      home: CleroTabPage(
        tab: CleroTab.home,
        sections: [SizedBox(height: 100.0, child: Text('first'))],
        sideSections: [SizedBox(height: 300.0, child: Text('second'))],
        button: Text('button', textAlign: TextAlign.center),
      ),
    ));
    final top = tester.getTopLeft(find.text('button')).dy;
    expect(top, greaterThan(tester.getBottomLeft(find.text('second')).dy));
    expect(tester.getCenter(find.text('button')).dx, 590.0);
  });

  testWidgets('large text on a tablet: one column', (tester) async {
    resize(tester, _tablet);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(page());
    expect(isSideBySide(tester), isFalse);
  });

  testWidgets('turning the tablet keeps what was entered', (tester) async {
    resize(tester, _tablet);
    await tester.pumpWidget(page(sideBySideFrom: 1100.0));
    expect(isSideBySide(tester), isFalse);
    await tester.enterText(find.byType(TextField), '4500');

    tester.view.physicalSize = _tabletOnItsSide;
    await tester.pump();
    expect(isSideBySide(tester), isTrue);
    expect(find.text('4500'), findsOneWidget);
  });

  for (final (name, size, isCentered) in [
    ('phone', _phone, false),
    ('tablet', _tabletOnItsSide, true),
  ]) {
    testWidgets(
        '$name: a sheet opens ${isCentered ? 'in the middle' : 'below'}',
        (tester) async {
      resize(tester, size);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCleroSheet(
              context,
              const CleroSheet(
                icon: Icons.info,
                children: [SizedBox(height: 100.0, child: TextField())],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(find.byType(CleroSheet));
      if (isCentered) {
        expect(sheet.width, 560.0);
        expect(sheet.center, size.center(Offset.zero));
      } else {
        expect(sheet.width, size.width);
        expect(sheet.bottom, size.height);
      }

      // The keyboard does not cover it.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300.0);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(CleroSheet)).bottom,
        lessThanOrEqualTo(size.height - 300.0),
      );
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(10.0, 10.0));
      await tester.pumpAndSettle();
      expect(find.byType(CleroSheet), findsNothing);
    });
  }
}
