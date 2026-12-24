import 'package:clero/components/clero_button.dart';
import 'package:clero/components/clero_date_field.dart';
import 'package:clero/components/clero_drop_down.dart';
import 'package:clero/components/clero_sheet.dart';
import 'package:clero/components/clero_text_field.dart';
import 'package:clero/flutter_flow/form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Closing a sheet is easy, but must not lose what the user entered.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const question = 'Discard your changes?';
  const title = 'The sheet';
  final isOpen = find.text(title);

  Future<void> openSheet(WidgetTester tester, Widget sheet) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showCleroSheet(context, sheet),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(isOpen, findsOneWidget);
  }

  final waysToClose = <String, Future<void> Function(WidgetTester)>{
    'Cancel': (tester) => tester.tap(find.text('Cancel')),
    'tapping outside': (tester) => tester.tapAt(const Offset(300, 40)),
    'swiping down': (tester) =>
        tester.fling(isOpen, const Offset(0, 400), 1500),
  };

  for (final MapEntry(key: name, value: close) in waysToClose.entries) {
    testWidgets('$name closes an untouched form', (tester) async {
      await openSheet(tester, const _Form());
      await close(tester);
      await tester.pumpAndSettle();
      expect(isOpen, findsNothing);
    });

    testWidgets('$name asks before an entry is lost', (tester) async {
      await openSheet(tester, const _Form());
      await tester.enterText(find.byType(TextFormField), '4500');
      await tester.pumpAndSettle();

      await close(tester);
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('4500'), findsOneWidget);

      await close(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(isOpen, findsNothing);
    });
  }

  testWidgets('a chosen date or list value counts as an entry', (tester) async {
    for (final choose in [
      () async => tester.tap(find.descendant(
          of: find.byType(CleroDateField), matching: find.byType(InkWell))),
      () async {
        await tester.tap(find.text('Select'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('March').last);
      },
    ]) {
      await openSheet(tester, const _Form());
      await choose();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(isOpen, findsNothing);
    }
  });

  testWidgets('saving closes the form without asking', (tester) async {
    await openSheet(tester, const _Form());
    await tester.enterText(find.byType(TextFormField), '4500');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);
    expect(isOpen, findsNothing);
  });

  testWidgets('information has "Close" or a cross', (tester) async {
    await openSheet(
      tester,
      const CleroSheet(icon: Icons.info, title: title, children: []),
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(isOpen, findsNothing);

    await openSheet(
      tester,
      const CleroSheet(
        icon: Icons.info,
        title: title,
        hasCross: true,
        children: [],
      ),
    );
    expect(find.text('Close'), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(isOpen, findsNothing);
  });
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _month = FormFieldController<String>(null);
  DateTime? _date;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.edit,
        title: 'The sheet',
        button: CleroButton(
          text: 'Save',
          onPressed: () async => Navigator.pop(context),
        ),
        children: [
          CleroDateField(
            date: _date,
            onPick: () => setState(() => _date = DateTime(2027)),
          ),
          CleroTextField(controller: _text, focusNode: _focus),
          CleroDropDown(
            label: 'Month',
            controller: _month,
            options: cleroMonths,
            onChanged: (_) => setState(() {}),
          ),
        ],
      );
}
