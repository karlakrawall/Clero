import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';

/// The `extra` of a page change without an animation.
const withoutAnimation = <String, dynamic>{
  kTransitionInfoKey: TransitionInfo(
    hasTransition: true,
    transitionType: PageTransitionType.fade,
    duration: Duration.zero,
  ),
};

/// The page changes of the app: a main page, such as a tab, replaces the
/// others at once, and a page on top of another one slides in.
extension CleroNavigation on BuildContext {
  /// Replaces all open pages at once.
  void goWithoutAnimation(
    String routeName, {
    Map<String, String> queryParameters = const {},
  }) =>
      goNamed(
        routeName,
        queryParameters: queryParameters,
        extra: withoutAnimation,
      );

  /// Opens a page on top of this one with the animation of the phone. On an
  /// iPhone it slides in and can be swiped back.
  void openPage(
    String routeName, {
    Map<String, String> queryParameters = const {},
    Map<String, dynamic>? extra,
  }) {
    // A second tap while the page opens must not open it twice.
    if (ModalRoute.of(this)?.isCurrent == false) {
      return;
    }
    pushNamed(routeName, queryParameters: queryParameters, extra: extra);
  }

  /// Goes back to the page below, or to [parentRouteName] if there is none.
  void closePage(String parentRouteName) =>
      canPop() ? pop() : goWithoutAnimation(parentRouteName);
}
