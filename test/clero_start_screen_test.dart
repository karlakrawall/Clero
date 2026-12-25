import 'package:clero/components/clero_start_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app({required bool loading}) => MaterialApp(
        home: CleroStartOverlay(loading: loading, child: const Text('page')),
      );

  testWidgets('keeps flying while the app loads, then shows the page',
      (tester) async {
    await tester.pumpWidget(app(loading: true));
    await tester.pump(const Duration(seconds: 20));
    expect(find.byType(CleroStartScreen), findsOneWidget);
    expect(find.text('Clero'), findsOneWidget);

    await tester.pumpWidget(app(loading: false));
    await tester.pumpAndSettle();
    expect(find.byType(CleroStartScreen), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('does not come back once the app has started', (tester) async {
    await tester.pumpWidget(app(loading: true));
    await tester.pumpWidget(app(loading: false));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(loading: true));
    await tester.pump();
    expect(find.byType(CleroStartScreen), findsNothing);
  });

  testWidgets('stands still and is shorter with reduced motion',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(app(loading: true));
    // Would time out if the plane were flying.
    await tester.pumpAndSettle();
    expect(find.byType(CleroStartScreen), findsOneWidget);
    expect(CleroStartScreen.duration, const Duration(seconds: 1));

    await tester.pumpWidget(app(loading: false));
    await tester.pumpAndSettle();
    expect(find.byType(CleroStartScreen), findsNothing);
  });
}
