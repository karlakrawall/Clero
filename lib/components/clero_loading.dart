import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// A progress circle that only appears if loading takes a moment, so that it
/// doesn't flash when a page opens.
class CleroLoading extends StatelessWidget {
  const CleroLoading({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: const Interval(0.6, 1.0),
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(CleroColors.violet),
            ),
          ),
        ),
      );
}
