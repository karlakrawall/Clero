import 'package:clero/auth/base_auth_user_provider.dart';
import 'package:clero/components/clero_navigation.dart';
import 'package:clero/components/clero_nav_bar.dart';
import 'package:clero/flutter_flow/flutter_flow_theme.dart';
import 'package:clero/index.dart';
import 'package:clero/flutter_flow/nav/nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GoRouter router;

  Future<void> openApp(WidgetTester tester, String initialLocation) async {
    FFRoute page(String name, String path, WidgetBuilder builder) => FFRoute(
          name: name,
          path: path,
          builder: (_, __) => Builder(builder: builder),
        );
    final appState = AppStateNotifier.instance
      ..update(_User())
      ..stopShowingSplashImage();
    router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        page(
          SalaryCalculationWidget.routeName,
          SalaryCalculationWidget.routePath,
          (context) => Scaffold(
            body: TextButton(
              onPressed: () => context.openPage(ResultEarningsWidget.routeName),
              child: const Text('open'),
            ),
            bottomNavigationBar: const CleroNavBar(current: CleroTab.earnings),
          ),
        ),
        page(
          ResultEarningsWidget.routeName,
          ResultEarningsWidget.routePath,
          (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    context.closePage(SalaryCalculationWidget.routeName),
                child: const Text('back'),
              ),
            ),
          ),
        ),
        page(
          DashboardWidget.routeName,
          DashboardWidget.routePath,
          (_) => const Scaffold(body: Text('home page')),
        ),
      ].map((route) => route.toRoute(appState)).toList(),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(
      theme: cleroThemeData(Brightness.light),
      routerConfig: router,
    ));
    await tester.pumpAndSettle();
  }

  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('a page slides in on top and can be swiped back', (tester) async {
    await openApp(tester, SalaryCalculationWidget.routePath);
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // The page below stays visible and moves along.
    expect(find.text('open'), findsOneWidget);
    expect(tester.getTopLeft(find.text('open')).dx, lessThan(0));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsNothing);

    await tester.flingFrom(const Offset(5, 300), const Offset(500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('back'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  }, variant: iPhone);

  testWidgets('the back button returns to the page below', (tester) async {
    await openApp(tester, SalaryCalculationWidget.routePath);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(router.canPop(), isFalse);
  }, variant: iPhone);

  testWidgets('without a page below, back opens the parent page',
      (tester) async {
    await openApp(tester, ResultEarningsWidget.routePath);
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  }, variant: iPhone);

  testWidgets('a double tap opens the page once', (tester) async {
    await openApp(tester, SalaryCalculationWidget.routePath);
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.tap(find.text('open'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  }, variant: iPhone);

  testWidgets('the tabs switch at once', (tester) async {
    await openApp(tester, SalaryCalculationWidget.routePath);
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('open'), findsNothing);
    expect(tester.getTopLeft(find.text('home page')), Offset.zero);
  }, variant: iPhone);
}

class _User extends Fake implements BaseAuthUser {
  @override
  bool get loggedIn => true;

  @override
  String? get uid => 'user-1';
}
