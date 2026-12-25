import 'dart:math' as math;

import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// The plane of the Clero logo, circling with a trail behind it. Used wherever
/// the app is busy, instead of a standard progress circle.
class CleroLoader extends StatefulWidget {
  const CleroLoader({
    super.key,
    this.size = 64.0,
    this.color = CleroColors.violet,
  });

  final double size;
  final Color color;

  /// The time for one round.
  static const duration = Duration(milliseconds: 1800);

  @override
  State<CleroLoader> createState() => _CleroLoaderState();
}

class _CleroLoaderState extends State<CleroLoader>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: CleroLoader.duration)
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _LoaderPainter(_controller, widget.color),
          ),
        ),
      );
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const _fullTurn = 2 * math.pi;
  static const _dots = 24;

  /// Below this size, as in a button, the plane is drawn larger and the dotted
  /// route is left out, so that it stays recognizable.
  static const _smallSize = 40.0;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final isSmall = side < _smallSize;
    final planeLength = side * (isSmall ? 0.54 : 0.36);
    final radius = (side - planeLength) / 2 + side * (isSmall ? 0.07 : 0.0);
    final strokeWidth = side * (isSmall ? 0.075 : 0.04);

    // The plane speeds up on the way down and slows down on the way up.
    final turn = progress.value * _fullTurn;
    final angle = turn + 0.35 * math.sin(turn) - math.pi / 2;
    final trail = math.pi * (1.25 + 0.2 * math.sin(turn));

    // The trail starts just behind the tail.
    final gap = planeLength * 0.6 / radius;

    canvas.translate(size.width / 2, size.height / 2);

    if (!isSmall) {
      for (var i = 0; i < _dots; i++) {
        final direction = i * _fullTurn / _dots;
        // The dots fade out where the trail covers them.
        final behindPlane = (angle - direction) % _fullTurn;
        final uncovered = ((behindPlane - gap) / trail).clamp(0.0, 1.0);
        canvas.drawCircle(
          Offset.fromDirection(direction, radius),
          side * 0.012,
          Paint()..color = color.withValues(alpha: 0.28 * uncovered),
        );
      }
    }

    // From here on the plane is at the right of the circle, flying down.
    canvas.rotate(angle);
    final trailEnd = _fullTurn - gap;
    final trailStart = trailEnd - trail;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius),
      trailStart,
      trail,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..shader = SweepGradient(
          colors: [color.withValues(alpha: 0.0), color],
          stops: [trailStart / _fullTurn, trailEnd / _fullTurn],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );

    canvas
      ..translate(radius, 0.0)
      ..rotate(math.pi / 2)
      ..scale(planeLength)
      ..drawPath(_plane, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LoaderPainter oldDelegate) => oldDelegate.color != color;

  /// The plane of the logo, one unit long, centered and pointing right.
  static final Path _plane = _buildPlane();

  static Path _buildPlane() {
    // Traced from the logo, where the plane points to the upper right.
    final path = Path()
      ..moveTo(1454, 1112)
      ..lineTo(1387, 1180)
      ..lineTo(1154, 1152)
      ..lineTo(1125, 1182)
      ..lineTo(1301, 1266)
      ..lineTo(1226, 1341)
      ..lineTo(1145, 1325)
      ..lineTo(1112, 1357)
      ..lineTo(1226, 1406)
      ..lineTo(1275, 1520)
      ..lineTo(1307, 1488)
      ..lineTo(1291, 1406)
      ..lineTo(1367, 1330)
      ..lineTo(1451, 1507)
      ..lineTo(1481, 1477)
      ..lineTo(1454, 1243)
      ..lineTo(1521, 1177)
      ..arcToPoint(const Offset(1454, 1112),
          radius: const Radius.circular(46), clockwise: false)
      ..close();
    final toUnit = Matrix4.identity()
      ..scale(1 / 461)
      ..rotateZ(math.pi / 4)
      ..translate(-1357.0, -1275.0);
    return path.transform(toUnit.storage);
  }
}
