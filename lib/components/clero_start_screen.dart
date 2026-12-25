import 'dart:math' as math;
import 'dart:ui' as ui;

import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Shows [CleroStartScreen] on top of the app while [loading], then lets the
/// plane fly on and fades to the page below.
class CleroStartOverlay extends StatefulWidget {
  const CleroStartOverlay({
    super.key,
    required this.loading,
    required this.child,
  });

  final bool loading;
  final Widget child;

  @override
  State<CleroStartOverlay> createState() => _CleroStartOverlayState();
}

class _CleroStartOverlayState extends State<CleroStartOverlay>
    with SingleTickerProviderStateMixin {
  late final _leaving = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: widget.loading ? 0.0 : 1.0,
  )..addStatusListener((_) => setState(() {}));
  // The words go first, so that they do not mix with those of the page.
  late final _opacity = ReverseAnimation(
      CurvedAnimation(parent: _leaving, curve: const Interval(0.35, 1.0)));

  @override
  void didUpdateWidget(CleroStartOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The start screen never comes back, for example after signing out.
    if (!widget.loading && _leaving.value == 0.0) {
      _leaving.forward();
    }
  }

  @override
  void dispose() {
    _leaving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (!_leaving.isCompleted)
            FadeTransition(
              opacity: _opacity,
              child: CleroStartScreen(leaving: _leaving),
            ),
        ],
      );
}

/// The animated screen while the app starts: a plane over the Alps, while the
/// evening turns into night.
class CleroStartScreen extends StatefulWidget {
  const CleroStartScreen({super.key, required this.leaving});

  /// From 0 to 1 while the plane leaves the screen.
  final Animation<double> leaving;

  /// How long the start screen stays, even if the app is ready earlier.
  static Duration get duration => _reduceMotion
      ? const Duration(milliseconds: 1000)
      : const Duration(milliseconds: 2800);

  /// iPhones and Android phones report this setting under different names.
  static bool get _reduceMotion {
    final features =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    return features.reduceMotion || features.disableAnimations;
  }

  @override
  State<CleroStartScreen> createState() => _CleroStartScreenState();
}

class _CleroStartScreenState extends State<CleroStartScreen>
    with SingleTickerProviderStateMixin {
  late final _wordsOpacity = ReverseAnimation(
      CurvedAnimation(parent: widget.leaving, curve: const Interval(0.0, 0.4)));

  /// Seconds since the start. Without motion, the finished picture is shown.
  final _seconds =
      ValueNotifier(CleroStartScreen._reduceMotion ? _finishedAt : 0.0);
  late final Ticker _ticker;

  static const _finishedAt = 3.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) => _seconds.value =
        elapsed.inMicroseconds / Duration.microsecondsPerSecond);
    if (!CleroStartScreen._reduceMotion) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Material(
          color: CleroColors.nightViolet,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: _FlightPainter(_seconds, widget.leaving),
                ),
              ),
              FadeTransition(
                  opacity: _wordsOpacity, child: _buildWords(context)),
            ],
          ),
        ),
      );

  Widget _buildWords(BuildContext context) {
    // Larger on tablets, like the plane.
    final scale = _scaleFor(MediaQuery.sizeOf(context)).clamp(1.0, 1.6);
    return Align(
      alignment: const Alignment(0.0, -0.5),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RisingText(
              seconds: _seconds,
              start: 1.0,
              child: Text(
                'Clero',
                style: CleroText.pageTitle.copyWith(
                  color: Colors.white,
                  fontSize: 48.0 * scale,
                  height: 1.2,
                ),
              ),
            ),
            SizedBox(height: 8.0 * scale),
            _RisingText(
              seconds: _seconds,
              start: 1.3,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 280.0 * scale),
                child: Text(
                  'Know your recency and deadlines, and stay on track.',
                  textAlign: TextAlign.center,
                  style: CleroText.body.copyWith(
                    color: CleroColors.lilacText,
                    fontSize: 15.0 * scale,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Everything is drawn for a phone of 390 points and grows on tablets.
double _scaleFor(Size size) =>
    math.min(size.width / 390.0, size.height / 700.0);

/// Fades in and moves up a little, [start] seconds after the start.
class _RisingText extends StatelessWidget {
  const _RisingText({
    required this.seconds,
    required this.start,
    required this.child,
  });

  final ValueNotifier<double> seconds;
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: seconds,
        builder: (context, seconds, child) {
          final shown = _progress(seconds, start, 0.7, Curves.easeOutCubic);
          return Opacity(
            opacity: shown,
            child: Transform.translate(
              offset: Offset(0.0, 10.0 * (1.0 - shown)),
              child: child,
            ),
          );
        },
        child: child,
      );
}

/// How far a movement is that begins at [start] and takes [length] seconds.
double _progress(double seconds, double start, double length,
        [Curve curve = Curves.easeInOut]) =>
    curve.transform(((seconds - start) / length).clamp(0.0, 1.0));

/// From [evening] to [night] by way of [dusk], which keeps the colour from
/// turning grey in between.
Color _dusk(Color evening, Color dusk, Color night, double progress) =>
    progress < 0.5
        ? Color.lerp(evening, dusk, progress * 2.0)!
        : Color.lerp(dusk, night, progress * 2.0 - 1.0)!;

class _FlightPainter extends CustomPainter {
  _FlightPainter(this.seconds, this.leaving)
      : super(repaint: Listenable.merge([seconds, leaving]));

  final ValueNotifier<double> seconds;
  final Animation<double> leaving;

  static const _warmLight = Color(0xFFFFE0A3);

  /// The width of one piece of landscape, which repeats endlessly.
  static const _tile = 390.0;

  @override
  void paint(Canvas canvas, Size size) {
    final time = seconds.value;
    final scale = _scaleFor(size);
    final night = _progress(time, 0.0, 2.6);

    _paintSky(canvas, size, night);
    _paintStars(canvas, size, scale, time);
    _paintMoon(canvas, size, scale, time);

    _repeat(canvas, size, scale, 0.60, time * 34.0, (canvas) {
      canvas.drawPath(
          _mountains,
          Paint()
            ..color = Color.lerp(
                const Color(0xFF7A4FA8), const Color(0xFF4B3286), night)!);
      canvas.drawPath(
          _snow,
          Paint()
            ..color = Color.lerp(
                const Color(0xFFFFE3D6), const Color(0xFFC9BBEA), night)!);
    });
    _repeat(canvas, size, scale, 0.70, time * 75.0, (canvas) {
      canvas.drawPath(
          _farClouds,
          Paint()
            ..color = _dusk(const Color(0xFFE9A9B4), const Color(0xFFAD74B4),
                const Color(0xFF674DA3), night));
    });

    _paintPlane(canvas, size, scale, time);

    _repeat(canvas, size, scale, 0.80, time * 150.0, (canvas) {
      canvas.drawPath(
          _nearClouds,
          Paint()
            ..color = _dusk(const Color(0xFFFFD9CC), const Color(0xFFB282BE),
                CleroColors.violetLine, night));
    });

    // Fades in from the plain launch screen of the phone.
    final cover = 1.0 - _progress(time, 0.0, 0.35, Curves.easeOut);
    if (cover > 0.0) {
      canvas.drawRect(Offset.zero & size,
          Paint()..color = CleroColors.nightViolet.withValues(alpha: cover));
    }
  }

  void _paintSky(Canvas canvas, Size size, double night) {
    const evening = [
      Color(0xFF45298A),
      Color(0xFF8A57BE),
      Color(0xFFF0A08F),
      Color(0xFFFFCFA0),
    ];
    const dark = [
      Color(0xFF1E1042),
      Color(0xFF2E1960),
      Color(0xFF4A2F8A),
      Color(0xFF6B4BB0),
    ];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0.0, size.height * 0.85),
          [
            for (var i = 0; i < dark.length; i++)
              Color.lerp(evening[i], dark[i], night)!,
          ],
          const [0.0, 0.4, 0.78, 1.0],
        ),
    );
  }

  void _paintStars(Canvas canvas, Size size, double scale, double time) {
    final shown = _progress(time, 0.7, 1.9, Curves.easeOut);
    if (shown == 0.0) {
      return;
    }
    // No stars behind the words.
    final words = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.27),
        width: 300.0 * scale,
        height: 150.0 * scale);
    // The same stars at every start.
    final random = math.Random(7);
    final count = (34 * size.width / (390.0 * scale)).round();
    for (var i = 0; i < count; i++) {
      final position = Offset(random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.55);
      final radius = (0.7 + random.nextDouble() * 0.9) * scale;
      final twinkle = i % 4 == 0 ? 0.65 + 0.35 * math.sin(time * 4.0 + i) : 0.9;
      if (words.contains(position)) {
        continue;
      }
      canvas.drawCircle(position, radius,
          Paint()..color = Colors.white.withValues(alpha: shown * twinkle));
    }
  }

  void _paintMoon(Canvas canvas, Size size, double scale, double time) {
    final risen = _progress(time, 0.3, 2.3, Curves.easeOutCubic);
    canvas
      ..save()
      ..translate(
          size.width * 0.8, size.height * 0.135 + 60.0 * scale * (1.0 - risen))
      ..scale(scale);
    canvas.drawCircle(
      Offset.zero,
      60.0,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, 60.0, [
          CleroColors.lilacText.withValues(alpha: 0.35 * risen),
          CleroColors.lilacText.withValues(alpha: 0.0),
        ]),
    );
    canvas.drawCircle(Offset.zero, 24.0,
        Paint()..color = const Color(0xFFF6F1FF).withValues(alpha: risen));
    final craters = Paint()
      ..color = const Color(0xFFDDD2F3).withValues(alpha: risen);
    canvas
      ..drawCircle(const Offset(-8.0, -6.0), 4.0, craters)
      ..drawCircle(const Offset(7.0, 8.0), 3.0, craters)
      ..drawCircle(const Offset(8.0, -10.0), 2.0, craters)
      ..restore();
  }

  /// Draws a piece of landscape side by side across the screen, moved to the
  /// left by [distance]. Its top is at the height [top] of the screen.
  void _repeat(Canvas canvas, Size size, double scale, double top,
      double distance, void Function(Canvas) paintTile) {
    canvas
      ..save()
      ..translate(0.0, size.height * top)
      ..scale(scale)
      ..translate(-(distance % _tile), 0.0);
    final tiles = (size.width / scale / _tile).ceil() + 1;
    for (var i = 0; i < tiles; i++) {
      paintTile(canvas);
      canvas.translate(_tile, 0.0);
    }
    canvas.restore();
  }

  void _paintPlane(Canvas canvas, Size size, double scale, double time) {
    // It comes in from the left, levels off, and leaves to the upper right.
    final arrived = _progress(time, 0.0, 1.7, Curves.easeOutCubic);
    final left = CleroStartScreen._reduceMotion
        ? 0.0
        : Curves.easeInCubic.transform(leaving.value);
    final outside = size.width / 2 + 130.0 * scale;
    canvas
      ..save()
      ..translate(
        size.width / 2 - outside * (1.0 - arrived) + outside * left,
        size.height * 0.575 +
            46.0 * scale * (1.0 - arrived) -
            90.0 * scale * left +
            2.5 * scale * math.sin(time * 2.6),
      )
      ..rotate(-0.05 - 0.1 * (1.0 - arrived) - 0.12 * left)
      ..scale(scale)
      ..translate(-100.0, 0.0);

    final lights = _progress(time, 1.3, 1.0);

    // Behind the plane: its trails.
    for (final y in const [2.0, 14.0]) {
      final trail = Rect.fromLTRB(-230.0, y, 60.0, y + 2.4);
      canvas.drawRect(
        trail,
        Paint()
          ..shader = ui.Gradient.linear(trail.centerLeft, trail.centerRight, [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.45),
          ]),
      );
    }

    // The landing light.
    canvas.drawPath(
      _beam,
      Paint()
        ..shader = ui.Gradient.linear(
            const Offset(194.0, 0.0), const Offset(330.0, 0.0), [
          _warmLight.withValues(alpha: 0.45 * lights),
          _warmLight.withValues(alpha: 0.0),
        ]),
    );

    canvas
      ..drawPath(_farWing, Paint()..color = const Color(0xFF9C84CF))
      ..drawPath(_fin, Paint()..color = CleroColors.violet)
      ..drawPath(_body, Paint()..color = const Color(0xFFFBF9FF))
      ..save()
      ..clipPath(_body)
      ..drawRect(const Rect.fromLTRB(0.0, 4.0, 200.0, 14.0),
          Paint()..color = const Color(0xFFCDBDEE))
      ..restore()
      ..drawPath(_tailWing, Paint()..color = const Color(0xFFA68FD8))
      ..drawPath(_cockpit, Paint()..color = CleroColors.nightViolet);

    for (var i = 0; i < 14; i++) {
      // The windows light up one after the other.
      final lit = _progress(time, 1.2 + i * 0.06, 0.3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(52.0 + i * 8.0, -7.0, 3.6, 5.2),
            const Radius.circular(1.6)),
        Paint()
          ..color = Color.lerp(
              const Color(0xFF6D55A6), const Color(0xFFFFC65C), lit)!,
      );
    }

    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTRB(93.0, 11.0, 119.0, 22.0),
              const Radius.circular(5.0)),
          Paint()..color = CleroColors.violet)
      ..drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTRB(114.5, 11.0, 119.0, 22.0),
              const Radius.circular(2.2)),
          Paint()..color = const Color(0xFFFBF9FF))
      ..drawPath(_nearWing, Paint()..color = const Color(0xFFB7A2E3));

    // The red light on the roof and the white one on the wing flash.
    _paintFlash(canvas, const Offset(104.0, -14.0), const Color(0xFFFF6B6B),
        lights * _flash(time, 0.0));
    _paintFlash(canvas, const Offset(50.0, 35.0), Colors.white,
        lights * _flash(time, 0.5));
    canvas.restore();
  }

  /// A short flash once a second.
  double _flash(double time, double offset) =>
      math.pow(math.max(0.0, math.sin((time + offset) * 2.0 * math.pi)), 4.0)
          as double;

  void _paintFlash(
      Canvas canvas, Offset position, Color color, double strength) {
    canvas
      ..drawCircle(
        position,
        11.0,
        Paint()
          ..shader = ui.Gradient.radial(position, 11.0, [
            color.withValues(alpha: 0.8 * strength),
            color.withValues(alpha: 0.0),
          ]),
      )
      ..drawCircle(position, 1.8,
          Paint()..color = color.withValues(alpha: 0.4 + 0.6 * strength));
  }

  @override
  bool shouldRepaint(_FlightPainter oldDelegate) => false;

  // The plane is 200 points long, with its nose at the right.
  static final _body = Path()
    ..moveTo(4, -9)
    ..cubicTo(20, -12, 40, -13, 60, -13)
    ..lineTo(160, -13)
    ..cubicTo(178, -13, 192, -6, 196, 1)
    ..cubicTo(192, 8, 178, 11, 160, 11)
    ..lineTo(72, 11)
    ..cubicTo(46, 11, 22, 2, 4, -9)
    ..close();

  static final _fin = Path()
    ..moveTo(8, -9)
    ..lineTo(1, -42)
    ..quadraticBezierTo(1, -45, 5, -45)
    ..lineTo(13, -45)
    ..quadraticBezierTo(17, -45, 19, -42)
    ..lineTo(34, -19)
    ..quadraticBezierTo(39, -13, 50, -12)
    ..close();

  static final _tailWing = Path()
    ..moveTo(38, -5)
    ..lineTo(17, -6)
    ..lineTo(0, 5)
    ..quadraticBezierTo(-1, 7, 2, 7)
    ..lineTo(9, 7)
    ..close();

  static final _cockpit = Path()
    ..moveTo(171, -8.5)
    ..lineTo(178, -8.5)
    ..quadraticBezierTo(185, -6, 189, -2.5)
    ..lineTo(173, -2.5)
    ..quadraticBezierTo(171, -2.5, 171, -4.5)
    ..close();

  static final _nearWing = Path()
    ..moveTo(126, 5)
    ..lineTo(90, 5)
    ..lineTo(48, 33)
    ..quadraticBezierTo(46, 36, 50, 36)
    ..lineTo(58, 36)
    ..quadraticBezierTo(62, 36, 65, 34)
    ..close();

  static final _farWing = Path()
    ..moveTo(122, -11)
    ..lineTo(98, -11)
    ..lineTo(76, -28)
    ..quadraticBezierTo(75, -30, 78, -30)
    ..lineTo(84, -30)
    ..close();

  static final _beam = Path()
    ..moveTo(194, -1)
    ..lineTo(330, -22)
    ..lineTo(330, 30)
    ..lineTo(194, 4)
    ..close();

  /// Each mountain: where its peak is, how high it is, and half its width.
  static const _peaks = [
    (35.0, 70.0, 75.0),
    (105.0, 108.0, 85.0),
    (180.0, 78.0, 70.0),
    (250.0, 122.0, 95.0),
    (330.0, 88.0, 80.0),
  ];

  static final _mountains = _buildMountains();

  static Path _buildMountains() {
    const ground = 130.0;
    final path = Path()
      ..addRect(const Rect.fromLTRB(0.0, ground - 1.0, _tile + 0.5, 700.0));
    // The mountains at the edges continue on the next piece.
    for (final shift in const [-_tile, 0.0, _tile]) {
      for (final (x, height, half) in _peaks) {
        path.addPolygon([
          Offset(x + shift - half, ground),
          Offset(x + shift, ground - height),
          Offset(x + shift + half, ground),
        ], true);
      }
    }
    return Path.combine(PathOperation.intersect, path,
        Path()..addRect(const Rect.fromLTRB(0.0, 0.0, _tile + 0.5, 700.0)));
  }

  static final _snow = _buildSnow();

  static Path _buildSnow() {
    final path = Path();
    for (final (x, height, half) in _peaks) {
      final top = 130.0 - height;
      final depth = height * 0.26;
      final width = half * 0.26;
      path.addPolygon([
        Offset(x, top),
        Offset(x + width, top + depth),
        Offset(x + width * 0.45, top + depth * 0.72),
        Offset(x + width * 0.05, top + depth * 1.1),
        Offset(x - width * 0.4, top + depth * 0.7),
        Offset(x - width, top + depth),
      ], true);
    }
    return path;
  }

  /// A closed cover of clouds: circles in a row on a filled area.
  static Path _buildClouds(List<(double, double, double)> puffs, double top) {
    var path = Path()..addRect(Rect.fromLTRB(0.0, top, _tile + 0.5, 700.0));
    for (final shift in const [-_tile, 0.0, _tile]) {
      for (final (x, y, radius) in puffs) {
        path.addOval(
            Rect.fromCircle(center: Offset(x + shift, y), radius: radius));
      }
    }
    return Path.combine(PathOperation.intersect, path,
        Path()..addRect(const Rect.fromLTRB(0.0, -100.0, _tile + 0.5, 700.0)));
  }

  static final _farClouds = _buildClouds(const [
    (20.0, 44.0, 26.0),
    (58.0, 34.0, 32.0),
    (100.0, 46.0, 26.0),
    (150.0, 52.0, 22.0),
    (196.0, 42.0, 30.0),
    (240.0, 32.0, 34.0),
    (284.0, 46.0, 26.0),
    (330.0, 52.0, 24.0),
    (366.0, 48.0, 24.0),
  ], 48.0);

  static final _nearClouds = _buildClouds(const [
    (10.0, 50.0, 40.0),
    (70.0, 62.0, 34.0),
    (128.0, 44.0, 46.0),
    (188.0, 58.0, 38.0),
    (246.0, 66.0, 34.0),
    (300.0, 46.0, 44.0),
    (350.0, 62.0, 36.0),
  ], 64.0);
}
