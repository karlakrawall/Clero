// The Clero loader takes the place of the standard progress circle.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clero/components/clero_loader.dart';
import 'package:clero/flutter_flow/flutter_flow_widgets.dart';

void main() {
  testWidgets('a button shows the loader until its work is done',
      (tester) async {
    final work = Completer<void>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FFButtonWidget(
          text: 'Save',
          onPressed: () => work.future,
          options: const FFButtonOptions(
            width: 200.0,
            height: 54.0,
            color: Colors.black,
            textStyle: TextStyle(color: Colors.white, fontSize: 17.0),
          ),
        ),
      ),
    ));
    expect(find.byType(CleroLoader), findsNothing);
    final size = tester.getSize(find.byType(FFButtonWidget));

    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CleroLoader), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.widget<CleroLoader>(find.byType(CleroLoader)).color,
        Colors.white);
    expect(tester.getSize(find.byType(FFButtonWidget)), size);

    work.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CleroLoader), findsNothing);
    expect(find.text('Save'), findsOneWidget);
  });
}
