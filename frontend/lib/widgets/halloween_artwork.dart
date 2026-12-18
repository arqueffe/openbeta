import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Main hero illustration used in seasonal banners and headers.
class HalloweenArtwork extends StatelessWidget {
  const HalloweenArtwork({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1.25,
          child: CustomPaint(
            painter: _HalloweenPainter(
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      );
}

/// Full-screen non-interactive ambient layer with flying bats, bobbing ghosts,
/// corner cobwebs, twinkling stars, and little pumpkins tucked around the screen.
class HalloweenAmbientOverlay extends StatefulWidget {
  final bool? enableAnimation;

  const HalloweenAmbientOverlay({super.key, this.enableAnimation});

  @override
  State<HalloweenAmbientOverlay> createState() =>
      _HalloweenAmbientOverlayState();
}

class _HalloweenAmbientOverlayState extends State<HalloweenAmbientOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate {
    if (widget.enableAnimation != null) {
      return widget.enableAnimation!;
    }
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    if (bindingName.contains('Test')) {
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
      value: 0.35,
    );
    if (_shouldAnimate) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_shouldAnimate && !disableAnimations && !_controller.isAnimating) {
      _controller.repeat();
    } else if (disableAnimations && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _HalloweenAmbientPainter(
                progress: _controller.value,
                dark: dark,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

/// Decorative header overlay for AppBars and drawer headers.
class HalloweenAppBarDecoration extends StatelessWidget {
  const HalloweenAppBarDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: _HalloweenAppBarPainter(
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Decorative frame around the interactive climbing wall.
class HalloweenWallDecoration extends StatelessWidget {
  const HalloweenWallDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: _HalloweenWallPainter(
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Cute mini corner mascot (pumpkin, ghost, bat, witch hat, cobweb+spider, duo)
/// placed on route cards and summary cards across the app.
class HalloweenCardCorner extends StatelessWidget {
  final int seed;

  const HalloweenCardCorner({super.key, required this.seed});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          width: 68,
          height: 58,
          child: CustomPaint(
            painter: _HalloweenCardCornerPainter(
              variant: seed.abs() % 6,
              dark: dark,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Cute Halloween Vector Drawing Primitives
// ---------------------------------------------------------------------------

void _drawCuteBat(
  Canvas canvas,
  Offset center, {
  required double scale,
  required double wingFlap, // -1.0 (down) to 1.0 (up)
  double rotation = 0,
  Color bodyColor = const Color(0xFF3E2259),
  Color wingInnerColor = const Color(0xFF6B3FA0),
  Color eyeColor = const Color(0xFFFFD166),
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);
  canvas.scale(scale);

  final paint = Paint()..isAntiAlias = true;
  final tipY = -12.0 * wingFlap - 4.0;
  final midY = -6.0 * wingFlap + 3.0;

  // Left & Right flapping wings
  final wings = Path()
    ..moveTo(-5, 0)
    ..quadraticBezierTo(-16, tipY - 10, -28, tipY)
    ..quadraticBezierTo(-22, midY + 4, -19, 8)
    ..quadraticBezierTo(-13, midY + 2, -10, 7)
    ..quadraticBezierTo(-6, 4, -4, 5)
    ..lineTo(4, 5)
    ..quadraticBezierTo(6, 4, 10, 7)
    ..quadraticBezierTo(13, midY + 2, 19, 8)
    ..quadraticBezierTo(22, midY + 4, 28, tipY)
    ..quadraticBezierTo(16, tipY - 10, 5, 0)
    ..close();
  canvas.drawPath(wings, paint..color = bodyColor);

  // Subtle inner wing membrane highlight
  final innerLeft = Path()
    ..moveTo(-6, 1)
    ..quadraticBezierTo(-15, tipY - 5, -23, tipY + 2)
    ..quadraticBezierTo(-18, midY + 3, -10, 5)
    ..close();
  final innerRight = Path()
    ..moveTo(6, 1)
    ..quadraticBezierTo(15, tipY - 5, 23, tipY + 2)
    ..quadraticBezierTo(18, midY + 3, 10, 5)
    ..close();
  canvas.drawPath(
      innerLeft, paint..color = wingInnerColor.withValues(alpha: 0.55));
  canvas.drawPath(
      innerRight, paint..color = wingInnerColor.withValues(alpha: 0.55));

  // Plump cute body
  canvas.drawOval(
    const Rect.fromLTWH(-7.5, -6.5, 15, 14),
    paint..color = bodyColor,
  );

  // Pointy ears
  final ears = Path()
    ..moveTo(-6, -4)
    ..lineTo(-8.5, -12.5)
    ..lineTo(-2, -6)
    ..moveTo(6, -4)
    ..lineTo(8.5, -12.5)
    ..lineTo(2, -6)
    ..close();
  canvas.drawPath(ears, paint..color = bodyColor);

  // Inner pink ears
  final innerEars = Path()
    ..moveTo(-5.5, -5)
    ..lineTo(-7.2, -10.2)
    ..lineTo(-3, -6)
    ..moveTo(5.5, -5)
    ..lineTo(7.2, -10.2)
    ..lineTo(3, -6)
    ..close();
  canvas.drawPath(innerEars, paint..color = const Color(0xFFF497B6));

  // Glowing cute eyes
  canvas.drawCircle(const Offset(-3.2, -1.2), 1.9, paint..color = eyeColor);
  canvas.drawCircle(const Offset(3.2, -1.2), 1.9, paint..color = eyeColor);
  canvas.drawCircle(
      const Offset(-2.7, -1.6), 0.7, paint..color = Colors.white);
  canvas.drawCircle(const Offset(3.7, -1.6), 0.7, paint..color = Colors.white);

  // Rosy cheeks
  canvas.drawOval(
    const Rect.fromLTWH(-6.5, 0.2, 3.2, 1.8),
    paint..color = const Color(0xFFF497B6).withValues(alpha: 0.7),
  );
  canvas.drawOval(
    const Rect.fromLTWH(3.3, 0.2, 3.2, 1.8),
    paint..color = const Color(0xFFF497B6).withValues(alpha: 0.7),
  );

  // Tiny cute smile + fangs
  final fangLeft = Path()
    ..moveTo(-2.5, 2.2)
    ..lineTo(-1.5, 4.5)
    ..lineTo(-0.6, 2.3)
    ..close();
  final fangRight = Path()
    ..moveTo(0.6, 2.3)
    ..lineTo(1.5, 4.5)
    ..lineTo(2.5, 2.2)
    ..close();
  canvas.drawPath(fangLeft, paint..color = Colors.white);
  canvas.drawPath(fangRight, paint..color = Colors.white);

  canvas.restore();
}

void _drawCutePumpkin(
  Canvas canvas,
  Offset center, {
  required double scale,
  bool carvedGlow = false,
  bool withWitchHat = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);

  final paint = Paint()..isAntiAlias = true;
  const ink = Color(0xFF3B1F47);

  // Soft shadow underneath
  canvas.drawOval(
    const Rect.fromLTWH(-26, 15, 52, 9),
    paint..color = const Color(0x33241033),
  );

  // Stem & curly green vine
  final stem = Path()
    ..moveTo(-3, -15)
    ..quadraticBezierTo(-5, -26, 3, -28)
    ..quadraticBezierTo(6, -27, 4, -15)
    ..close();
  canvas.drawPath(stem, paint..color = const Color(0xFF4E7D44));

  final vine = Path()
    ..moveTo(2, -20)
    ..cubicTo(12, -26, 18, -17, 13, -13)
    ..cubicTo(9, -10, 16, -6, 21, -11);
  canvas.drawPath(
    vine,
    Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF6DA35B)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2,
  );

  // Cute leaf
  final leaf = Path()
    ..moveTo(-2, -19)
    ..quadraticBezierTo(-14, -27, -16, -18)
    ..quadraticBezierTo(-10, -12, -2, -19);
  canvas.drawPath(leaf, paint..color = const Color(0xFF7BB369));

  // Outer pumpkin ribs
  canvas.drawOval(
    const Rect.fromLTWH(-25, -16, 50, 36),
    paint..color = const Color(0xFFE86F1C),
  );
  // Mid ribs
  canvas.drawOval(
    const Rect.fromLTWH(-18, -17, 22, 38),
    paint..color = const Color(0xFFF6872E),
  );
  canvas.drawOval(
    const Rect.fromLTWH(-4, -17, 22, 38),
    paint..color = const Color(0xFFF6872E),
  );
  // Center bright rib
  canvas.drawOval(
    const Rect.fromLTWH(-10, -18, 20, 39),
    paint..color = const Color(0xFFFF9E40),
  );

  // Subtle rib crease lines
  final creasePaint = Paint()
    ..isAntiAlias = true
    ..color = const Color(0xFFD45B12)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.4;
  canvas.drawPath(
    Path()
      ..moveTo(-9, -15)
      ..quadraticBezierTo(-15, 0, -9, 18),
    creasePaint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(9, -15)
      ..quadraticBezierTo(15, 0, 9, 18),
    creasePaint,
  );

  if (carvedGlow) {
    const glowColor = Color(0xFFFFF07C);
    // Triangle glowing eyes
    final leftEye = Path()
      ..moveTo(-13, -2)
      ..lineTo(-8, -9)
      ..lineTo(-4, -2)
      ..close();
    final rightEye = Path()
      ..moveTo(4, -2)
      ..lineTo(8, -9)
      ..lineTo(13, -2)
      ..close();
    canvas.drawPath(leftEye, paint..color = glowColor);
    canvas.drawPath(rightEye, paint..color = glowColor);

    // Cute carved toothy grin
    final grin = Path()
      ..moveTo(-12, 4)
      ..quadraticBezierTo(-6, 13, 0, 12)
      ..quadraticBezierTo(6, 13, 12, 4)
      ..lineTo(4, 6)
      ..lineTo(4, 3)
      ..lineTo(-1, 3)
      ..lineTo(-1, 6)
      ..close();
    canvas.drawPath(grin, paint..color = glowColor);
  } else {
    // Kawaii eyes with white shine
    canvas.drawOval(
      const Rect.fromLTWH(-12, -5, 4.8, 6.2),
      paint..color = ink,
    );
    canvas.drawOval(
      const Rect.fromLTWH(7.2, -5, 4.8, 6.2),
      paint..color = ink,
    );
    canvas.drawCircle(
        const Offset(-10.4, -3.2), 1.3, paint..color = Colors.white);
    canvas.drawCircle(
        const Offset(8.8, -3.2), 1.3, paint..color = Colors.white);

    // Rosy cheeks
    canvas.drawOval(
      const Rect.fromLTWH(-17, 1.5, 7.5, 4.2),
      paint..color = const Color(0xFFF26B7A).withValues(alpha: 0.65),
    );
    canvas.drawOval(
      const Rect.fromLTWH(9.5, 1.5, 7.5, 4.2),
      paint..color = const Color(0xFFF26B7A).withValues(alpha: 0.65),
    );

    // Cute cat-like/happy smile
    canvas.drawPath(
      Path()
        ..moveTo(-6, 4)
        ..quadraticBezierTo(0, 11, 6, 4),
      Paint()
        ..isAntiAlias = true
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.4,
    );
  }

  if (withWitchHat) {
    _drawMiniWitchHat(canvas, const Offset(2, -21), scale: 0.85, tilt: 0.14);
  }

  canvas.restore();
}

void _drawCuteGhost(
  Canvas canvas,
  Offset center, {
  required double scale,
  double sway = 0.0,
  bool withHat = false,
  bool dark = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(sway * 0.08);
  canvas.scale(scale);

  final paint = Paint()..isAntiAlias = true;
  const ink = Color(0xFF3E2554);

  // Subtle outer magical aura
  canvas.drawCircle(
    const Offset(0, -2),
    26,
    paint
      ..color = (dark ? const Color(0x38B983FF) : const Color(0x289D65DF)),
  );

  final tailShift = sway * 3.0;
  final ghost = Path()
    ..moveTo(-18, 18)
    ..lineTo(-16, -6)
    ..cubicTo(-16, -28, 16, -28, 16, -6)
    ..lineTo(18 + tailShift * 0.4, 18)
    ..quadraticBezierTo(13 + tailShift, 26, 8 + tailShift * 0.5, 18)
    ..quadraticBezierTo(3 + tailShift * 0.3, 26, -2, 18)
    ..quadraticBezierTo(-7 + tailShift * 0.3, 26, -12, 18)
    ..quadraticBezierTo(-15, 24, -18, 18)
    ..close();

  canvas.drawPath(ghost, paint..color = const Color(0xFFFFFDFB));
  canvas.drawPath(
    ghost,
    Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFBFA0DC)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.0,
  );

  // Waving little arms
  final leftArm = Path()
    ..moveTo(-14, -1)
    ..quadraticBezierTo(-24, -8 + sway * 2, -22, 2);
  final rightArm = Path()
    ..moveTo(14, -1)
    ..quadraticBezierTo(24, -10 - sway * 2, 22, 0);
  final armStroke = Paint()
    ..isAntiAlias = true
    ..color = const Color(0xFFBFA0DC)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.2;
  canvas.drawPath(leftArm, armStroke);
  canvas.drawPath(rightArm, armStroke);

  // Cute big eyes
  canvas.drawOval(const Rect.fromLTWH(-9, -11, 4.6, 6.5), paint..color = ink);
  canvas.drawOval(const Rect.fromLTWH(4.4, -11, 4.6, 6.5), paint..color = ink);
  canvas.drawCircle(
      const Offset(-7.4, -9.2), 1.3, paint..color = Colors.white);
  canvas.drawCircle(const Offset(6.0, -9.2), 1.3, paint..color = Colors.white);

  // Blushing pink cheeks
  canvas.drawOval(
    const Rect.fromLTWH(-13.5, -3.5, 6.8, 3.8),
    paint..color = const Color(0xFFF5ABB8),
  );
  canvas.drawOval(
    const Rect.fromLTWH(6.7, -3.5, 6.8, 3.8),
    paint..color = const Color(0xFFF5ABB8),
  );

  // Happy 'o' or curved mouth
  canvas.drawPath(
    Path()
      ..moveTo(-3.8, -2.2)
      ..quadraticBezierTo(0, 3.2, 3.8, -2.2),
    Paint()
      ..isAntiAlias = true
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0,
  );

  if (withHat) {
    _drawMiniWitchHat(canvas, const Offset(1, -22), scale: 0.9, tilt: 0.16);
  }

  canvas.restore();
}

void _drawMiniWitchHat(
  Canvas canvas,
  Offset center, {
  double scale = 1.0,
  double tilt = 0.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(tilt);
  canvas.scale(scale);

  final paint = Paint()..isAntiAlias = true;
  const hatPurple = Color(0xFF3E1F5E);
  const hatDark = Color(0xFF28113E);

  // Cone
  final cone = Path()
    ..moveTo(-13, 3)
    ..quadraticBezierTo(-6, -15, 7, -21)
    ..quadraticBezierTo(13, -22, 11, -15)
    ..quadraticBezierTo(6, -11, 13, 3)
    ..close();
  canvas.drawPath(cone, paint..color = hatPurple);

  // Orange ribbon band
  final ribbon = Path()
    ..moveTo(-12.5, 0)
    ..quadraticBezierTo(0, 3, 12.5, 0)
    ..lineTo(13.5, 4)
    ..quadraticBezierTo(0, 7, -13.5, 4)
    ..close();
  canvas.drawPath(ribbon, paint..color = const Color(0xFFFF7A1F));

  // Golden buckle
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-3.5, -0.5, 7, 5.5),
      const Radius.circular(1.2),
    ),
    Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );

  // Wide brim
  canvas.drawOval(
    const Rect.fromLTWH(-21, 1, 42, 8),
    paint..color = hatDark,
  );

  canvas.restore();
}

void _drawCornerCobweb(
  Canvas canvas,
  Offset corner, {
  required double radius,
  required bool flipX,
  bool flipY = false,
  required Color color,
  bool withSpider = false,
}) {
  canvas.save();
  canvas.translate(corner.dx, corner.dy);
  canvas.scale(flipX ? -1 : 1, flipY ? -1 : 1);

  final webPaint = Paint()
    ..isAntiAlias = true
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.25;

  const angles = [0.08, 0.42, 0.78, 1.14, 1.48];
  for (final angle in angles) {
    canvas.drawLine(
      Offset.zero,
      Offset(math.cos(angle) * radius, math.sin(angle) * radius),
      webPaint,
    );
  }

  for (final ring in [0.34, 0.64, 0.92]) {
    final r = radius * ring;
    final path = Path();
    for (var i = 0; i < angles.length; i++) {
      final p = Offset(
        math.cos(angles[i]) * r,
        math.sin(angles[i]) * r,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        final prevAngle = (angles[i - 1] + angles[i]) / 2;
        final control = Offset(
          math.cos(prevAngle) * r * 0.86,
          math.sin(prevAngle) * r * 0.86,
        );
        path.quadraticBezierTo(control.dx, control.dy, p.dx, p.dy);
      }
    }
    canvas.drawPath(path, webPaint);
  }

  if (withSpider) {
    final spiderX = radius * 0.54;
    final spiderY = radius * 0.72;
    canvas.drawLine(
      Offset(spiderX, radius * 0.25),
      Offset(spiderX, spiderY),
      webPaint,
    );
    final spiderPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF341B4D);
    canvas.drawCircle(Offset(spiderX, spiderY), 5.2, spiderPaint);
    final legPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF341B4D)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2;
    for (final dy in [-2.5, 0.0, 2.5]) {
      canvas.drawLine(
        Offset(spiderX - 4, spiderY + dy * 0.5),
        Offset(spiderX - 9, spiderY + dy),
        legPaint,
      );
      canvas.drawLine(
        Offset(spiderX + 4, spiderY + dy * 0.5),
        Offset(spiderX + 9, spiderY + dy),
        legPaint,
      );
    }
    // Cute big spider eyes
    canvas.drawCircle(
      Offset(spiderX - 1.8, spiderY - 0.5),
      1.3,
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawCircle(
      Offset(spiderX + 1.8, spiderY - 0.5),
      1.3,
      Paint()..color = const Color(0xFFFFD166),
    );
  }

  canvas.restore();
}

void _drawSparkleStar(
  Canvas canvas,
  Offset center,
  double radius,
  Color color,
) {
  final x = center.dx;
  final y = center.dy;
  final path = Path()
    ..moveTo(x, y - radius)
    ..quadraticBezierTo(x + radius * 0.2, y - radius * 0.2, x + radius, y)
    ..quadraticBezierTo(x + radius * 0.2, y + radius * 0.2, x, y + radius)
    ..quadraticBezierTo(x - radius * 0.2, y + radius * 0.2, x - radius, y)
    ..quadraticBezierTo(x - radius * 0.2, y - radius * 0.2, x, y - radius);
  canvas.drawPath(
    path,
    Paint()
      ..isAntiAlias = true
      ..color = color,
  );
}

void _drawCrescentMoon(
  Canvas canvas,
  Offset center,
  double radius,
  Color color,
) {
  final outer = Path()
    ..addOval(Rect.fromCircle(center: center, radius: radius));
  final inner = Path()
    ..addOval(
      Rect.fromCircle(
        center: center.translate(radius * 0.38, -radius * 0.18),
        radius: radius * 0.82,
      ),
    );
  final crescent = Path.combine(PathOperation.difference, outer, inner);
  canvas.drawPath(
    crescent,
    Paint()
      ..isAntiAlias = true
      ..color = color,
  );
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------

class _HalloweenPainter extends CustomPainter {
  final bool dark;

  const _HalloweenPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 160);
    final paint = Paint()..isAntiAlias = true;

    // Ground shadow
    canvas.drawOval(
      const Rect.fromLTWH(16, 134, 170, 14),
      paint..color = dark ? const Color(0x5512071F) : const Color(0x443B1B54),
    );

    // Glowing crescent moon & stars in background
    _drawCrescentMoon(
      canvas,
      const Offset(166, 32),
      16,
      const Color(0xFFFFD166),
    );
    _drawSparkleStar(canvas, const Offset(22, 38), 8, const Color(0xFFD8B4FE));
    _drawSparkleStar(canvas, const Offset(180, 88), 7, const Color(0xFFFFBF59));
    _drawSparkleStar(canvas, const Offset(98, 16), 6, const Color(0xFFFFD166));
    canvas.drawCircle(
      const Offset(142, 22),
      2.5,
      paint..color = const Color(0xFFE9D5FF),
    );
    canvas.drawCircle(
      const Offset(16, 102),
      2.5,
      paint..color = const Color(0xFFFFBF59),
    );

    // Cute ghost with witch hat on the right
    _drawCuteGhost(
      canvas,
      const Offset(135, 92),
      scale: 1.45,
      sway: -0.2,
      withHat: true,
      dark: true,
    );

    // Main cute pumpkin on the left + baby carved pumpkin in front
    _drawCutePumpkin(
      canvas,
      const Offset(66, 108),
      scale: 1.38,
      carvedGlow: false,
    );
    _drawCutePumpkin(
      canvas,
      const Offset(104, 124),
      scale: 0.72,
      carvedGlow: true,
    );

    // Two cute flying bats
    _drawCuteBat(
      canvas,
      const Offset(46, 34),
      scale: 0.92,
      wingFlap: 0.65,
      rotation: -0.18,
      bodyColor: const Color(0xFF4C2872),
      wingInnerColor: const Color(0xFF9D65DF),
    );
    _drawCuteBat(
      canvas,
      const Offset(94, 44),
      scale: 0.62,
      wingFlap: -0.45,
      rotation: 0.14,
      bodyColor: const Color(0xFF5E338C),
      wingInnerColor: const Color(0xFFB983FF),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HalloweenPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class _HalloweenAmbientPainter extends CustomPainter {
  final double progress;
  final bool dark;

  const _HalloweenAmbientPainter({
    required this.progress,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final webColor = dark
        ? const Color(0xFFB983FF).withValues(alpha: 0.22)
        : const Color(0xFF6B3FA0).withValues(alpha: 0.16);

    // Top-left and top-right cobwebs + dangling cute spider
    _drawCornerCobweb(
      canvas,
      const Offset(0, 56),
      radius: math.min(size.width * 0.24, 96),
      flipX: false,
      color: webColor,
    );
    _drawCornerCobweb(
      canvas,
      Offset(size.width, 56),
      radius: math.min(size.width * 0.26, 108),
      flipX: true,
      color: webColor,
      withSpider: true,
    );

    // Twinkling stars & spooky wisps along the edges
    final starAlpha = 0.35 + 0.25 * math.sin(progress * math.pi * 4);
    final starGold = const Color(0xFFFFB703).withValues(alpha: starAlpha);
    final starViolet = (dark
            ? const Color(0xFFD8B4FE)
            : const Color(0xFF7C3AED))
        .withValues(alpha: starAlpha * 0.85);

    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.08, size.height * 0.22),
      6.5,
      starGold,
    );
    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.91, size.height * 0.30),
      7.0,
      starViolet,
    );
    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.06, size.height * 0.64),
      6.0,
      starViolet,
    );
    _drawSparkleStar(
      canvas,
      Offset(size.width * 0.93, size.height * 0.72),
      6.5,
      starGold,
    );

    // Floating cute ghosts bobbing gently in the margins
    final bob1 = math.sin(progress * math.pi * 2) * 8;
    final bob2 = math.cos(progress * math.pi * 2 + 1.2) * 7;
    canvas.save();
    // Use a soft opacity so ambient ghosts never obscure text if content overlaps
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: dark ? 0.78 : 0.72),
    );

    _drawCuteGhost(
      canvas,
      Offset(26, size.height * 0.44 + bob1),
      scale: 0.66,
      sway: math.sin(progress * math.pi * 2),
      withHat: true,
      dark: dark,
    );
    _drawCuteGhost(
      canvas,
      Offset(size.width - 24, size.height * 0.58 + bob2),
      scale: 0.62,
      sway: -math.cos(progress * math.pi * 2),
      withHat: false,
      dark: dark,
    );

    // Little pumpkins perched near the bottom corners (above bottom nav)
    final bottomY = math.max(120.0, size.height - 74);
    _drawCutePumpkin(
      canvas,
      Offset(28, bottomY),
      scale: 0.62,
      carvedGlow: dark,
    );
    _drawCutePumpkin(
      canvas,
      Offset(size.width - 28, bottomY - 4),
      scale: 0.58,
      carvedGlow: !dark,
      withWitchHat: true,
    );

    // Flying bats gliding across the screen!
    final flights = <_BatFlight>[
      const _BatFlight(
        startPhase: 0.05,
        yFactor: 0.14,
        waveAmp: 18,
        scale: 0.68,
        leftToRight: true,
        flapCycles: 7,
      ),
      const _BatFlight(
        startPhase: 0.38,
        yFactor: 0.26,
        waveAmp: 22,
        scale: 0.54,
        leftToRight: false,
        flapCycles: 9,
      ),
      const _BatFlight(
        startPhase: 0.67,
        yFactor: 0.48,
        waveAmp: 16,
        scale: 0.48,
        leftToRight: true,
        flapCycles: 8,
      ),
      const _BatFlight(
        startPhase: 0.82,
        yFactor: 0.76,
        waveAmp: 14,
        scale: 0.56,
        leftToRight: false,
        flapCycles: 6,
      ),
      const _BatFlight(
        startPhase: 0.21,
        yFactor: 0.11,
        waveAmp: 12,
        scale: 0.44,
        leftToRight: false,
        flapCycles: 10,
      ),
    ];

    for (final flight in flights) {
      final t = (progress + flight.startPhase) % 1.0;
      final horizontalSpan = size.width + 80;
      final x = flight.leftToRight
          ? -40 + horizontalSpan * t
          : size.width + 40 - horizontalSpan * t;
      final wave = math.sin(t * math.pi * 3) * flight.waveAmp;
      final y = size.height * flight.yFactor + wave;
      final flap = math.sin(
        (progress * flight.flapCycles + flight.startPhase) * math.pi * 2,
      );
      final tilt = math.cos(t * math.pi * 3) *
          0.16 *
          (flight.leftToRight ? 1 : -1);

      _drawCuteBat(
        canvas,
        Offset(x, y),
        scale: flight.scale,
        wingFlap: flap,
        rotation: tilt,
        bodyColor: dark ? const Color(0xFF6B3FA0) : const Color(0xFF3E1F5B),
        wingInnerColor:
            dark ? const Color(0xFFC084FC) : const Color(0xFF8B5CF6),
      );
    }

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HalloweenAmbientPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.dark != dark;
}

class _BatFlight {
  final double startPhase;
  final double yFactor;
  final double waveAmp;
  final double scale;
  final bool leftToRight;
  final int flapCycles;

  const _BatFlight({
    required this.startPhase,
    required this.yFactor,
    required this.waveAmp,
    required this.scale,
    required this.leftToRight,
    required this.flapCycles,
  });
}

class _HalloweenAppBarPainter extends CustomPainter {
  final bool dark;

  const _HalloweenAppBarPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final webColor = const Color(0xFFE9D5FF).withValues(alpha: 0.22);
    _drawCornerCobweb(
      canvas,
      Offset.zero,
      radius: math.min(54, size.height * 0.95),
      flipX: false,
      color: webColor,
    );
    _drawCornerCobweb(
      canvas,
      Offset(size.width, 0),
      radius: math.min(54, size.height * 0.95),
      flipX: true,
      color: webColor,
    );

    if (size.width >= 260) {
      _drawSparkleStar(
        canvas,
        Offset(size.width * 0.22, 16),
        4.5,
        const Color(0xFFFFD166).withValues(alpha: 0.7),
      );
      _drawSparkleStar(
        canvas,
        Offset(size.width * 0.78, 18),
        5.0,
        const Color(0xFFD8B4FE).withValues(alpha: 0.7),
      );
      _drawCuteBat(
        canvas,
        Offset(size.width * 0.16, size.height * 0.52),
        scale: 0.44,
        wingFlap: 0.55,
        rotation: -0.15,
        bodyColor: const Color(0xFF6B3FA0),
        wingInnerColor: const Color(0xFFC084FC),
      );
      _drawCuteBat(
        canvas,
        Offset(size.width * 0.84, size.height * 0.42),
        scale: 0.40,
        wingFlap: -0.4,
        rotation: 0.18,
        bodyColor: const Color(0xFF6B3FA0),
        wingInnerColor: const Color(0xFFC084FC),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HalloweenAppBarPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class _HalloweenWallPainter extends CustomPainter {
  final bool dark;

  const _HalloweenWallPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final webColor = dark
        ? const Color(0xFFD8B4FE).withValues(alpha: 0.30)
        : const Color(0xFF5B2D8B).withValues(alpha: 0.22);

    _drawCornerCobweb(
      canvas,
      Offset.zero,
      radius: math.min(68, size.width * 0.18),
      flipX: false,
      color: webColor,
    );
    _drawCornerCobweb(
      canvas,
      Offset(size.width, 0),
      radius: math.min(72, size.width * 0.20),
      flipX: true,
      color: webColor,
      withSpider: true,
    );

    // Crescent moon & fluttering bats at the top of the climbing wall
    _drawCrescentMoon(
      canvas,
      Offset(size.width - 42, 24),
      12,
      const Color(0xFFFFB703),
    );
    _drawCuteBat(
      canvas,
      Offset(size.width * 0.18, 20),
      scale: 0.55,
      wingFlap: 0.7,
      rotation: -0.15,
    );
    _drawCuteBat(
      canvas,
      Offset(size.width * 0.76, 26),
      scale: 0.48,
      wingFlap: -0.5,
      rotation: 0.14,
    );

    // Cute ghost floating near top-left of the wall
    _drawCuteGhost(
      canvas,
      const Offset(26, 44),
      scale: 0.65,
      sway: 0.25,
      withHat: true,
      dark: dark,
    );

    // Smiling pumpkins sitting at the bottom corners of the climbing wall mat
    _drawCutePumpkin(
      canvas,
      Offset(26, size.height - 18),
      scale: 0.66,
      carvedGlow: false,
    );
    _drawCutePumpkin(
      canvas,
      Offset(54, size.height - 13),
      scale: 0.42,
      carvedGlow: true,
    );
    _drawCutePumpkin(
      canvas,
      Offset(size.width - 26, size.height - 18),
      scale: 0.64,
      carvedGlow: true,
      withWitchHat: true,
    );
  }

  @override
  bool shouldRepaint(covariant _HalloweenWallPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class _HalloweenCardCornerPainter extends CustomPainter {
  final int variant;
  final bool dark;

  const _HalloweenCardCornerPainter({
    required this.variant,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final starColor =
        dark ? const Color(0xFFFFD166) : const Color(0xFFE85D04);
    final altStar =
        dark ? const Color(0xFFD8B4FE) : const Color(0xFF7C3AED);

    switch (variant) {
      case 0:
        // Smiling pumpkin + sparkle
        _drawSparkleStar(canvas, const Offset(18, 16), 4.5, altStar);
        _drawCutePumpkin(
          canvas,
          Offset(size.width - 22, size.height - 16),
          scale: 0.62,
          carvedGlow: false,
        );
        break;
      case 1:
        // Peeking cute ghost + star
        _drawSparkleStar(canvas, const Offset(16, 18), 4.5, starColor);
        _drawCuteGhost(
          canvas,
          Offset(size.width - 21, size.height - 18),
          scale: 0.66,
          sway: -0.25,
          withHat: false,
          dark: dark,
        );
        break;
      case 2:
        // Swooping cute bat + crescent moon
        _drawCrescentMoon(canvas, const Offset(52, 16), 7.5, starColor);
        _drawCuteBat(
          canvas,
          Offset(size.width - 26, size.height - 20),
          scale: 0.68,
          wingFlap: 0.6,
          rotation: -0.20,
        );
        break;
      case 3:
        // Pumpkin wearing a witch hat
        _drawSparkleStar(canvas, const Offset(16, 22), 4.0, starColor);
        _drawCutePumpkin(
          canvas,
          Offset(size.width - 22, size.height - 14),
          scale: 0.56,
          carvedGlow: true,
          withWitchHat: true,
        );
        break;
      case 4:
        // Corner cobweb with cute little spider
        _drawCornerCobweb(
          canvas,
          Offset(size.width, 0),
          radius: 48,
          flipX: true,
          color: (dark ? const Color(0xFFD8B4FE) : const Color(0xFF6B3FA0))
              .withValues(alpha: 0.34),
          withSpider: true,
        );
        break;
      default:
        // Ghost wearing a witch hat + tiny bat
        _drawCuteBat(
          canvas,
          const Offset(18, 16),
          scale: 0.38,
          wingFlap: -0.4,
          rotation: 0.18,
        );
        _drawCuteGhost(
          canvas,
          Offset(size.width - 20, size.height - 16),
          scale: 0.58,
          sway: 0.2,
          withHat: true,
          dark: dark,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _HalloweenCardCornerPainter oldDelegate) =>
      oldDelegate.variant != variant || oldDelegate.dark != dark;
}

