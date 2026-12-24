import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

enum CleroTab {
  home('Home', 'home'),
  earnings('Earnings', 'payments'),
  deadlines('Deadlines', 'today'),
  profile('Profile', 'account_box');

  const CleroTab(this.label, this._image);

  final String label;
  final String _image;

  /// The current tab has a filled icon.
  AssetImage icon({required bool isCurrent}) =>
      AssetImage('assets/images/$_image${isCurrent ? '_filled' : ''}.png');

  String get routeName => switch (this) {
        home => DashboardWidget.routeName,
        earnings => SalaryCalculationWidget.routeName,
        deadlines => DeadlineCalculatorWidget.routeName,
        profile => ProfileWidget.routeName,
      };
}

/// The bar with the four tabs. It floats above the bottom of the page.
class CleroNavBar extends StatelessWidget {
  const CleroNavBar({super.key, required this.current});

  static const height = 68.0;

  final CleroTab current;

  /// The space between the bar and the edge of the screen.
  static double bottomMargin(BuildContext context) =>
      math.max(24.0, MediaQuery.viewPaddingOf(context).bottom);

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        constraints: const BoxConstraints(maxWidth: 500.0),
        margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, bottomMargin(context)),
        padding: const EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          color: CleroColors.nightViolet,
          borderRadius: BorderRadius.circular(24.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x473A2170),
              offset: Offset(0.0, 10.0),
              blurRadius: 24.0,
            ),
          ],
        ),
        child: Row(
          children: [
            for (final tab in CleroTab.values) ...[
              if (tab.index > 0) const SizedBox(width: 2.0),
              Expanded(child: _Tab(tab: tab, isCurrent: tab == current)),
            ],
          ],
        ),
      );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.isCurrent});

  final CleroTab tab;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final color = isCurrent ? Colors.white : CleroColors.lilacText;
    return Semantics(
      button: true,
      selected: isCurrent,
      child: Material(
        color: isCurrent ? CleroColors.highlightOnViolet : Colors.transparent,
        borderRadius: BorderRadius.circular(18.0),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isCurrent
              ? null
              : () => context.goNamed(
                    tab.routeName,
                    extra: <String, dynamic>{
                      kTransitionInfoKey: const TransitionInfo(
                        hasTransition: true,
                        transitionType: PageTransitionType.fade,
                        duration: Duration(milliseconds: 0),
                      ),
                    },
                  ),
          child: SizedBox(
            height: 56.0,
            width: double.infinity,
            // Large system text shrinks to fit the tab.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Column(
                    children: [
                      ImageIcon(
                        tab.icon(isCurrent: isCurrent),
                        size: 24.0,
                        color: color,
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        tab.label,
                        style: CleroText.tabLabel.copyWith(
                          color: color,
                          fontWeight:
                              isCurrent ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ],
                  )),
            ),
          ),
        ),
      ),
    );
  }
}
