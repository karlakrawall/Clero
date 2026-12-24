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

extension CleroNavigation on BuildContext {
  void goWithoutAnimation(
    String routeName, {
    Map<String, String> queryParameters = const {},
  }) =>
      goNamed(
        routeName,
        queryParameters: queryParameters,
        extra: withoutAnimation,
      );
}
