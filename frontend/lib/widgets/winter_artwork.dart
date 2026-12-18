import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

const _ink = Color(0xFF1B2A41);
const _snow = Color(0xFFFFFFFF);
const _snowShade = Color(0xFFCFE4F5);
const _iceBlue = Color(0xFF9BD8F7);
const _berry = Color(0xFFD7344F);
const _carrot = Color(0xFFFF8C42);
const _blush = Color(0xFFF79AA8);

/// Main hero illustration: a snowman and a penguin in a little pine forest.
class WinterArtwork extends StatelessWidget {
  const WinterArtwork({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1.25,
          child: CustomPaint(painter: _WinterPainter()),
        ),
      );
}

/// Full-screen snowfall, with an aurora in dark mode and a parachuting penguin
/// that can be dragged and thrown around. Everything else ignores pointers.
class WinterAmbientOverlay extends StatefulWidget {
  final bool? enableAnimation;

  const WinterAmbientOverlay({super.key, this.enableAnimation});

  /// Hides the penguin while a screen with its own characters is on top.
  static final ValueNotifier<bool> penguinHidden = ValueNotifier(false);

  @override
  State<WinterAmbientOverlay> createState() => _WinterAmbientOverlayState();
}

class _WinterAmbientOverlayState extends State<WinterAmbientOverlay>
    with SingleTickerProviderStateMixin {
  static const _loopSeconds = 40.0;
  static const _penguinSize = Size(56, 92);
  static const _fallSpeed = 46.0;

  late final AnimationController _controller;
  final _random = math.Random();
  final _penguinFrame = ValueNotifier(0);

  Size _area = Size.zero;
  Offset? _penguin; // centre; null until the first layout
  Offset _velocity = const Offset(0, _fallSpeed);
  bool _dragging = false;
  double _respawnIn = 0;
  double _clock = 0;
  double _lastValue = 0;

  bool get _shouldAnimate =>
      widget.enableAnimation ??
      !WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_loopSeconds * 1000).round()),
      value: 0.3,
    )..addListener(_advancePenguin);
    _lastValue = _controller.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_shouldAnimate || reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _penguinFrame.dispose();
    super.dispose();
  }

  void _advancePenguin() {
    final dt = (((_controller.value - _lastValue) % 1.0) * _loopSeconds)
        .clamp(0.0, 0.05);
    _lastValue = _controller.value;
    final position = _penguin;
    if (position == null || WinterAmbientOverlay.penguinHidden.value) return;
    _clock += dt;
    if (_respawnIn > 0) {
      _respawnIn -= dt;
      if (_respawnIn > 0) return;
      _penguin = Offset(
        _area.width * (0.2 + _random.nextDouble() * 0.6),
        -_penguinSize.height / 2,
      );
      _velocity = const Offset(0, _fallSpeed);
    } else if (!_dragging) {
      // Throws fade back into a gentle, swaying descent.
      final settle = 1 - math.exp(-2.2 * dt);
      final drift = Offset(math.cos(_clock * 1.4) * 16, _fallSpeed);
      _velocity = Offset.lerp(_velocity, drift, settle)!;
      final next = position + _velocity * dt;
      _penguin = Offset(next.dx.clamp(20.0, math.max(20.0, _area.width - 20)),
          math.max(next.dy, -_penguinSize.height));
      if (next.dy > _area.height + _penguinSize.height) {
        _respawnIn = 14 + _random.nextDouble() * 10;
      }
    }
    _penguinFrame.value++;
  }

  void _layout(Size area) {
    if (area == _area) return;
    _area = area;
    final position = _penguin;
    _penguin = position == null
        ? Offset(area.width * 0.72, area.height * 0.3)
        : Offset(position.dx.clamp(0.0, area.width), position.dy);
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _layout(constraints.biggest);
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _WinterAmbientPainter(
                        progress: _controller,
                        dark: Theme.of(context).brightness == Brightness.dark,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: Listenable.merge(
                      [_penguinFrame, WinterAmbientOverlay.penguinHidden]),
                  builder: (context, _) => _buildPenguin(),
                ),
              ],
            );
          },
        ),
      );

  Widget _buildPenguin() {
    final position = _penguin;
    if (position == null ||
        _respawnIn > 0 ||
        WinterAmbientOverlay.penguinHidden.value) {
      return const SizedBox.shrink();
    }
    final sway = _dragging
        ? (_velocity.dx / 400).clamp(-1.6, 1.6)
        : math.sin(_clock * 1.4) + (_velocity.dx / 400).clamp(-1.2, 1.2);
    return Stack(
      children: [
        Positioned(
          left: position.dx - _penguinSize.width / 2,
          top: position.dy - _penguinSize.height / 2,
          width: _penguinSize.width,
          height: _penguinSize.height,
          child: MouseRegion(
            cursor: _dragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: GestureDetector(
              key: const Key('winter_parachute_penguin'),
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) {
                _dragging = true;
                _velocity = Offset.zero;
                _penguinFrame.value++;
              },
              onPanUpdate: (details) {
                final next = _penguin! + details.delta;
                _penguin = Offset(
                  next.dx.clamp(0.0, _area.width),
                  next.dy.clamp(0.0, _area.height),
                );
                _velocity = Offset.lerp(_velocity, details.delta * 60, 0.3)!;
                _penguinFrame.value++;
              },
              onPanEnd: (details) {
                final thrown = details.velocity.pixelsPerSecond;
                _velocity = Offset(thrown.dx.clamp(-700.0, 700.0),
                    thrown.dy.clamp(-700.0, 700.0));
                _dragging = false;
                _penguinFrame.value++;
              },
              onPanCancel: () {
                _dragging = false;
                _penguinFrame.value++;
              },
              child: CustomPaint(painter: _ParachutePenguinPainter(sway)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Snowy mountain skyline for AppBars and drawer headers.
class WinterAppBarDecoration extends StatelessWidget {
  const WinterAppBarDecoration({super.key});

  @override
  Widget build(BuildContext context) => _decoration(
        const CustomPaint(
          painter: _WinterAppBarPainter(),
          size: Size.infinite,
        ),
      );
}

/// Icicles and snowdrifts framing the interactive climbing wall, plus a penguin
/// and a snowman. Tap one to throw a snowball at the other; drag one around and
/// icicles start dropping from above.
class WinterWallDecoration extends StatefulWidget {
  const WinterWallDecoration({super.key});

  @override
  State<WinterWallDecoration> createState() => _WinterWallDecorationState();
}

class _WinterWallDecorationState extends State<WinterWallDecoration>
    with SingleTickerProviderStateMixin {
  final _fight = _SnowballFight();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  // Idle decorations cost nothing: the ticker only runs while things move.
  void _wake() {
    _fight.refresh();
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _lastTick).inMicroseconds / 1e6).clamp(0.0, 0.04);
    _lastTick = elapsed;
    _fight.advance(dt);
    if (_fight.isIdle) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _fight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _fight.layout(constraints.biggest);
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: CustomPaint(
                    painter: _WinterWallPainter(
                      dark: Theme.of(context).brightness == Brightness.dark,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _SnowballFightPainter(_fight)),
                  ),
                ),
                ListenableBuilder(
                  listenable: _fight,
                  builder: (context, _) => Stack(
                    children: [
                      for (final fighter in _fight.fighters)
                        _buildHandle(fighter),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

  Widget _buildHandle(_Fighter fighter) => Positioned(
        key: ValueKey(fighter.name),
        left: fighter.position.dx - 22,
        top: fighter.position.dy - 24,
        width: 44,
        height: 46,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: GestureDetector(
            key: Key('winter_fighter_${fighter.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _fight.throwSnowball(fighter);
              _wake();
            },
            onPanStart: (_) {
              _fight.grab(fighter);
              _wake();
            },
            onPanUpdate: (details) {
              _fight.drag(fighter, details.delta);
              _wake();
            },
            onPanEnd: (_) => _fight.release(fighter),
            onPanCancel: () => _fight.release(fighter),
          ),
        ),
      );
}

class _Fighter {
  final String name;
  Offset position = Offset.zero;
  double fallSpeed = 0;
  bool held = false;
  double dazed = 0; // seconds left seeing stars
  double throwing = 0; // seconds left in the throwing pose
  double splattered = 0; // seconds left covered in snow

  _Fighter(this.name);
}

class _Snowball {
  final _Fighter thrower;
  Offset position;
  Offset velocity;

  _Snowball(this.thrower, this.position, this.velocity);
}

class _Icicle {
  final double x;
  double y = 0;
  double speed = 0;
  double wobble = 0.45; // seconds of warning before it drops

  _Icicle(this.x);
}

class _SnowPuff {
  Offset position;
  Offset velocity;
  double life = 1;
  final double radius;

  _SnowPuff(this.position, this.velocity, this.radius);
}

/// Tiny simulation behind [WinterWallDecoration].
class _SnowballFight extends ChangeNotifier {
  static const _gravity = 620.0;

  final penguin = _Fighter('penguin');
  final snowman = _Fighter('snowman');
  late final fighters = [penguin, snowman];
  final snowballs = <_Snowball>[];
  final icicles = <_Icicle>[];
  final puffs = <_SnowPuff>[];
  final _random = math.Random();

  Size _size = Size.zero;
  double _nextIcicle = 0;
  double _scoreVisible = 0;
  double clock = 0;
  int dodged = 0;

  bool get showScore => _scoreVisible > 0 && dodged > 0;
  double get _ground => _size.height - 21;

  bool get isIdle =>
      snowballs.isEmpty &&
      icicles.isEmpty &&
      puffs.isEmpty &&
      _scoreVisible <= 0 &&
      fighters.every((f) =>
          !f.held &&
          f.dazed <= 0 &&
          f.throwing <= 0 &&
          f.splattered <= 0 &&
          f.position.dy >= _ground);

  void refresh() => notifyListeners();

  void layout(Size size) {
    if (size == _size) return;
    final first = _size.isEmpty;
    final previousWidth = _size.width;
    _size = size;
    if (first) {
      penguin.position = Offset(38, _ground);
      snowman.position = Offset(size.width - 26, _ground);
    } else {
      for (final fighter in fighters) {
        fighter.position = Offset(
          fighter.position.dx * size.width / previousWidth,
          _ground,
        );
      }
    }
    snowballs.clear();
    icicles.clear();
  }

  void throwSnowball(_Fighter thrower) {
    if (thrower.dazed > 0 || snowballs.length >= 8) return;
    final target = thrower == penguin ? snowman : penguin;
    final start = thrower.position + const Offset(0, -12);
    final path = target.position - start;
    final flight = 0.4 + path.distance / 900;
    thrower.throwing = 0.25;
    snowballs.add(_Snowball(
      thrower,
      start,
      Offset(path.dx / flight, path.dy / flight - _gravity * flight / 2),
    ));
  }

  void grab(_Fighter fighter) {
    if (fighter.dazed > 0) return;
    if (!fighters.any((f) => f.held)) {
      dodged = 0;
      _nextIcicle = 0.5;
    }
    fighter.held = true;
    fighter.fallSpeed = 0;
  }

  void drag(_Fighter fighter, Offset delta) {
    if (!fighter.held) return;
    final next = fighter.position + delta;
    fighter.position = Offset(
      next.dx.clamp(16.0, math.max(16.0, _size.width - 16)),
      next.dy.clamp(math.min(30.0, _ground), _ground),
    );
  }

  void release(_Fighter fighter) => fighter.held = false;

  void advance(double dt) {
    clock += dt;
    _scoreVisible = math.max(0, _scoreVisible - dt);
    for (final fighter in fighters) {
      fighter
        ..dazed = math.max(0, fighter.dazed - dt)
        ..throwing = math.max(0, fighter.throwing - dt)
        ..splattered = math.max(0, fighter.splattered - dt);
      if (!fighter.held && fighter.position.dy < _ground) {
        fighter.fallSpeed += _gravity * dt;
        fighter.position = Offset(
          fighter.position.dx,
          math.min(_ground, fighter.position.dy + fighter.fallSpeed * dt),
        );
      } else {
        fighter.fallSpeed = 0;
      }
    }
    _advanceSnowballs(dt);
    _advanceIcicles(dt);
    for (final puff in puffs) {
      puff
        ..velocity += Offset(0, 260 * dt)
        ..position += puff.velocity * dt
        ..life -= dt * 2;
    }
    puffs.removeWhere((puff) => puff.life <= 0);
    notifyListeners();
  }

  void _advanceSnowballs(double dt) {
    snowballs.removeWhere((ball) {
      ball.velocity += Offset(0, _gravity * dt);
      ball.position += ball.velocity * dt;
      final target = ball.thrower == penguin ? snowman : penguin;
      if ((ball.position - target.position).distance < 19) {
        target.splattered = 0.9;
        _burst(ball.position, 10);
        return true;
      }
      if (ball.position.dy > _size.height - 4) {
        _burst(ball.position, 5);
        return true;
      }
      return false;
    });
  }

  void _advanceIcicles(double dt) {
    final held = fighters.where((f) => f.held).toList();
    if (held.isNotEmpty) {
      _nextIcicle -= dt;
      if (_nextIcicle <= 0) {
        final victim = held[_random.nextInt(held.length)];
        // Quicker as the streak grows, but always avoidable.
        _nextIcicle = math.max(0.28, 0.7 - dodged * 0.025);
        icicles.add(_Icicle(
          (victim.position.dx + (_random.nextDouble() - 0.5) * 70)
              .clamp(8.0, math.max(8.0, _size.width - 8)),
        ));
      }
    }
    icicles.removeWhere((icicle) {
      if (icicle.wobble > 0) {
        icicle.wobble -= dt;
        return false;
      }
      icicle.speed += 780 * dt;
      icicle.y += icicle.speed * dt;
      final tip = Offset(icicle.x, icicle.y + 24);
      for (final fighter in held) {
        final gap = tip - fighter.position;
        if (gap.dx.abs() < 14 && gap.dy > -20 && gap.dy < 34) {
          fighter
            ..held = false
            ..dazed = 1.4;
          dodged = 0;
          _burst(tip, 14);
          return true;
        }
      }
      if (tip.dy > _size.height - 6) {
        if (held.isNotEmpty) {
          dodged++;
          _scoreVisible = 2.5;
        }
        _burst(tip, 6);
        return true;
      }
      return false;
    });
  }

  void _burst(Offset center, int count) {
    for (var i = 0; i < count; i++) {
      final angle = -math.pi * _random.nextDouble();
      final speed = 40 + _random.nextDouble() * 90;
      puffs.add(_SnowPuff(
        center,
        Offset(math.cos(angle) * speed, math.sin(angle) * speed),
        1.5 + _random.nextDouble() * 2.5,
      ));
    }
  }
}

class _SnowballFightPainter extends CustomPainter {
  final _SnowballFight fight;

  _SnowballFightPainter(this.fight) : super(repaint: fight);

  @override
  void paint(Canvas canvas, Size size) {
    for (final icicle in fight.icicles) {
      final shake = icicle.wobble > 0 ? math.sin(fight.clock * 60) * 1.5 : 0.0;
      final x = icicle.x + shake;
      canvas.drawPath(
        Path()
          ..moveTo(x - 5.5, icicle.y)
          ..lineTo(x + 5.5, icicle.y)
          ..lineTo(x, icicle.y + 26)
          ..close(),
        Paint()
          ..isAntiAlias = true
          ..shader = ui.Gradient.linear(
            Offset(0, icicle.y),
            Offset(0, icicle.y + 26),
            const [_snow, Color(0xFF6EC3EE)],
          ),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 5.5, icicle.y)
          ..lineTo(x, icicle.y + 26)
          ..lineTo(x + 5.5, icicle.y),
        _stroke(const Color(0xFF3F8FBF), 1),
      );
    }

    for (final fighter in fight.fighters) {
      final dazed = fighter.dazed > 0;
      final isPenguin = fighter == fight.penguin;
      final lean = dazed
          ? math.sin(fight.clock * 9) * 0.35
          : fighter.held
              ? math.sin(fight.clock * 12) * 0.12
              : fighter.throwing > 0
                  ? (isPenguin ? 0.25 : -0.25)
                  : 0.0;
      if (isPenguin) {
        drawPenguin(
          canvas,
          fighter.position,
          scale: 0.6,
          rotation: lean,
          flap: fighter.held || fighter.throwing > 0 ? 0.95 : 0.4,
        );
      } else {
        drawSnowman(canvas, fighter.position, scale: 0.62, rotation: lean);
      }
      if (fighter.splattered > 0) {
        final opacity = (fighter.splattered / 0.5).clamp(0.0, 1.0);
        for (final (dx, dy, r) in const [
          (-5.0, -8.0, 5.0),
          (5.0, -3.0, 6.0),
          (-2.0, 4.0, 4.5),
        ]) {
          final spot = fighter.position + Offset(dx, dy);
          canvas.drawCircle(
              spot, r + 0.8, _fill(_iceBlue.withValues(alpha: opacity)));
          canvas.drawCircle(spot, r, _fill(_snow.withValues(alpha: opacity)));
        }
      }
      if (dazed) {
        for (var i = 0; i < 3; i++) {
          final angle = fight.clock * 5 + i * math.pi * 2 / 3;
          drawStar(
            canvas,
            fighter.position +
                Offset(math.cos(angle) * 14, -25 + math.sin(angle) * 4),
            4,
            const Color(0xFFFFC93C),
          );
        }
      }
    }

    for (final ball in fight.snowballs) {
      canvas.drawCircle(ball.position, 5.4, _fill(const Color(0xFF8FBEDD)));
      canvas.drawCircle(ball.position, 4.5, _fill(_snow));
    }
    for (final puff in fight.puffs) {
      final opacity = puff.life.clamp(0.0, 1.0);
      canvas.drawCircle(puff.position, puff.radius + 0.6,
          _fill(const Color(0xFF8FBEDD).withValues(alpha: opacity * 0.7)));
      canvas.drawCircle(
          puff.position, puff.radius, _fill(_snow.withValues(alpha: opacity)));
    }

    if (fight.showScore) {
      final text = TextPainter(
        text: TextSpan(
          text: '${fight.dodged}',
          style: const TextStyle(
            color: _snow,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pill = Rect.fromCenter(
        center: Offset(size.width / 2, 18),
        width: text.width + 34,
        height: 24,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pill, const Radius.circular(12)),
        _fill(const Color(0xE60F2A47)),
      );
      drawSnowflake(canvas, pill.centerLeft + const Offset(13, 0), 6, _iceBlue);
      text.paint(canvas, pill.centerLeft + Offset(24, -text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _SnowballFightPainter oldDelegate) =>
      oldDelegate.fight != fight;
}

/// Small winter mascot placed in the corner of cards.
class WinterCardCorner extends StatelessWidget {
  final int seed;

  const WinterCardCorner({super.key, required this.seed});

  @override
  Widget build(BuildContext context) => _decoration(
        SizedBox(
          width: 68,
          height: 58,
          child: CustomPaint(
            painter: _WinterCardCornerPainter(
              variant: seed.abs() % 6,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      );
}

Widget _decoration(Widget child) =>
    IgnorePointer(child: ExcludeSemantics(child: child));

// ---------------------------------------------------------------------------
// Drawing primitives, shared with the winter skin of the secret arcade game.
// Characters are roughly 50 units tall and centred on their origin.
// ---------------------------------------------------------------------------

Paint _fill(Color color) => Paint()
  ..isAntiAlias = true
  ..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..isAntiAlias = true
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width;

void _transformed(
  Canvas canvas,
  Offset center,
  double scale,
  double rotation,
  VoidCallback draw,
) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);
  canvas.scale(scale);
  draw();
  canvas.restore();
}

void drawSnowflake(
  Canvas canvas,
  Offset center,
  double radius,
  Color color, {
  double rotation = 0,
}) {
  final path = Path();
  for (var arm = 0; arm < 6; arm++) {
    final angle = rotation + arm * math.pi / 3;
    Offset polar(double r, double a) =>
        center + Offset(math.cos(a) * r, math.sin(a) * r);
    final tip = polar(radius, angle);
    final fork = polar(radius * 0.55, angle);
    final left = polar(radius * 0.88, angle - 0.36);
    final right = polar(radius * 0.88, angle + 0.36);
    path
      ..moveTo(center.dx, center.dy)
      ..lineTo(tip.dx, tip.dy)
      ..moveTo(left.dx, left.dy)
      ..lineTo(fork.dx, fork.dy)
      ..lineTo(right.dx, right.dy);
  }
  canvas.drawPath(path, _stroke(color, math.max(1, radius * 0.14)));
}

/// Bobble hat whose brim is centred on [center].
void drawBeanie(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  double tilt = 0,
  Color color = _berry,
}) {
  _transformed(canvas, center, scale, tilt, () {
    final dome = Path()
      ..moveTo(-11, 0)
      ..cubicTo(-11, -17, 11, -17, 11, 0)
      ..close();
    canvas.drawPath(dome, _fill(color));
    canvas.drawPath(
      Path()
        ..moveTo(-4, -2)
        ..quadraticBezierTo(-5, -8, -2, -12)
        ..moveTo(4, -2)
        ..quadraticBezierTo(5, -8, 2, -12),
      _stroke(_snow.withValues(alpha: 0.35), 1.4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12.5, -3, 25, 6.5),
        const Radius.circular(3.2),
      ),
      _fill(_snow),
    );
    canvas.drawCircle(const Offset(0, -14), 4.2, _fill(_snow));
    canvas.drawCircle(const Offset(1, -13), 2.6, _fill(_snowShade));
  });
}

void drawPenguin(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  double rotation = 0,
  double flap = 0, // 0 (flippers down) to 1 (flippers up)
  Color hatColor = _berry,
}) {
  _transformed(canvas, center, scale, rotation, () {
    const body = Color(0xFF2B4162);
    // Feet
    canvas.drawOval(const Rect.fromLTWH(-12, 19, 11, 6), _fill(_carrot));
    canvas.drawOval(const Rect.fromLTWH(1, 19, 11, 6), _fill(_carrot));

    // Flippers
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * 13, -2);
      canvas.rotate(side * -(0.35 + flap * 1.7));
      canvas.drawOval(const Rect.fromLTWH(-4, -2, 8, 20), _fill(body));
      canvas.restore();
    }

    // Egg-shaped body, white tummy and face
    final egg = Path()
      ..moveTo(0, -22)
      ..cubicTo(15, -22, 18, -4, 17, 7)
      ..cubicTo(16, 19, 9, 22, 0, 22)
      ..cubicTo(-9, 22, -16, 19, -17, 7)
      ..cubicTo(-18, -4, -15, -22, 0, -22)
      ..close();
    canvas.drawPath(egg, _fill(body));
    // A faint rim keeps the penguin readable on dark surfaces.
    canvas.drawPath(egg, _stroke(_iceBlue.withValues(alpha: 0.55), 1.2));
    canvas.drawOval(const Rect.fromLTWH(-12, -2, 24, 23), _fill(_snow));
    canvas.drawOval(const Rect.fromLTWH(-12, -15, 13, 16), _fill(_snow));
    canvas.drawOval(const Rect.fromLTWH(-1, -15, 13, 16), _fill(_snow));

    // Face
    for (final x in const [-5.5, 5.5]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, -8), width: 4.2, height: 5.4),
        _fill(_ink),
      );
      canvas.drawCircle(Offset(x + 0.8, -9.4), 1.1, _fill(_snow));
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(x * 1.55, -3.4), width: 4.6, height: 2.8),
        _fill(_blush),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-3.4, -5.4)
        ..quadraticBezierTo(0, -7.4, 3.4, -5.4)
        ..lineTo(0, -1.2)
        ..close(),
      _fill(_carrot),
    );

    _drawScarf(canvas, y: 1.5, halfWidth: 15, color: hatColor);
    drawBeanie(canvas, const Offset(0, -18), scale: 1.05, color: hatColor);
  });
}

void _drawScarf(
  Canvas canvas, {
  required double y,
  required double halfWidth,
  required Color color,
}) {
  final dark = Color.lerp(color, _ink, 0.22)!;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(halfWidth * 0.25, y, 6, 14),
      const Radius.circular(2.5),
    ),
    _fill(dark),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-halfWidth, y - 1.5)
      ..quadraticBezierTo(0, y + 4.5, halfWidth, y - 1.5),
    _stroke(color, 5.2),
  );
}

void drawSnowman(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  double rotation = 0,
}) {
  _transformed(canvas, center, scale, rotation, () {
    // Twig arms
    final twig = _stroke(const Color(0xFF7A5542), 2);
    canvas.drawPath(
      Path()
        ..moveTo(-12, 3)
        ..lineTo(-24, -6)
        ..moveTo(-20, -3)
        ..lineTo(-25, -1)
        ..moveTo(12, 3)
        ..lineTo(24, -8)
        ..moveTo(20, -4.5)
        ..lineTo(20, -10),
      twig,
    );

    // Two shaded snowballs
    void ball(Offset c, double r) {
      canvas.drawCircle(c, r, _fill(_snowShade));
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
      canvas.drawCircle(c.translate(-r * 0.12, -r * 0.14), r, _fill(_snow));
      canvas.restore();
      canvas.drawCircle(c, r, _stroke(_iceBlue.withValues(alpha: 0.7), 1));
    }

    ball(const Offset(0, 10), 16);
    ball(const Offset(0, -10), 11.5);

    for (final y in const [8.0, 15.0]) {
      canvas.drawCircle(Offset(0, y), 1.7, _fill(_ink));
    }
    for (final x in const [-4.2, 4.2]) {
      canvas.drawCircle(Offset(x, -12), 1.7, _fill(_ink));
      canvas.drawCircle(Offset(x + 0.5, -12.6), 0.6, _fill(_snow));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x * 1.7, -8), width: 4, height: 2.4),
        _fill(_blush.withValues(alpha: 0.8)),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-1, -10.4)
        ..lineTo(10, -7.8)
        ..lineTo(-1, -7)
        ..close(),
      _fill(_carrot),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, -5)
        ..quadraticBezierTo(0, -2, 4, -5),
      _stroke(_ink, 1.3),
    );
    _drawScarf(canvas, y: 0, halfWidth: 10, color: const Color(0xFF2A9D8F));
    drawBeanie(
      canvas,
      const Offset(-1, -19),
      scale: 0.82,
      tilt: -0.12,
      color: const Color(0xFF2A9D8F),
    );
  });
}

/// Snow-laden pine standing on [base].
void drawSnowyPine(
  Canvas canvas,
  Offset base, {
  double scale = 1,
  Color color = const Color(0xFF2D6A5D),
}) {
  _transformed(canvas, base, scale, 0, () {
    canvas.drawRect(
      const Rect.fromLTWH(-2.5, -8, 5, 8),
      _fill(const Color(0xFF6B4A3A)),
    );
    for (final (top, half, height) in const [
      (-26.0, 15.0, 20.0),
      (-38.0, 12.0, 18.0),
      (-48.0, 8.5, 16.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, top)
          ..lineTo(half, top + height)
          ..quadraticBezierTo(0, top + height + 4, -half, top + height)
          ..close(),
        _fill(color),
      );
      final capX = half * 0.55;
      final capY = top + height * 0.55;
      canvas.drawPath(
        Path()
          ..moveTo(0, top - 1)
          ..lineTo(capX, capY)
          ..quadraticBezierTo(capX * 0.6, capY + 3, capX * 0.3, capY - 1)
          ..quadraticBezierTo(0, capY + 4, -capX * 0.35, capY - 1)
          ..quadraticBezierTo(-capX * 0.7, capY + 3, -capX, capY)
          ..close(),
        _fill(_snow),
      );
    }
  });
}

void drawStar(Canvas canvas, Offset center, double radius, Color color) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final angle = -math.pi / 2 + i * math.pi / 5;
    final r = i.isEven ? radius : radius * 0.45;
    final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  canvas.drawPath(path..close(), _fill(color));
}

const _giftColors = [
  (_berry, Color(0xFFFFD166)),
  (Color(0xFF2A9D8F), _snow),
  (Color(0xFF4F56C4), Color(0xFFFFB4C2)),
  (Color(0xFFFFB703), _berry),
];

/// Wrapped present, 20 units wide.
void drawGift(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  double rotation = 0,
  int variant = 0,
}) {
  final (box, ribbon) = _giftColors[variant % _giftColors.length];
  _transformed(canvas, center, scale, rotation, () {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(-9, -4, 18, 14), const Radius.circular(2)),
      _fill(box),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(-10.5, -7, 21, 5), const Radius.circular(1.5)),
      _fill(Color.lerp(box, _snow, 0.18)!),
    );
    canvas.drawRect(const Rect.fromLTWH(-2, -7, 4, 17), _fill(ribbon));
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, -7)
          ..cubicTo(side * 2, -15, side * 10, -14, side * 7, -8.5)
          ..close(),
        _fill(ribbon),
      );
    }
  });
}

/// Bag of presents whose size follows [gifts]; [center] is its middle.
void drawGiftSack(Canvas canvas, Offset center, {required int gifts}) {
  final fullness = (gifts / 20).clamp(0.0, 1.0);
  _transformed(canvas, center, 0.62 + fullness * 0.5, -0.18, () {
    for (var i = 0; i < math.min(3, gifts); i++) {
      drawGift(canvas, Offset((i - 1) * 8.0, -17 - (i == 1 ? 3 : 0)),
          scale: 0.62, rotation: (i - 1) * 0.35, variant: i + 1);
    }
    canvas.drawPath(
      Path()
        ..moveTo(-9, -13)
        ..cubicTo(-24, -2, -19, 19, 0, 19)
        ..cubicTo(19, 19, 24, -2, 9, -13)
        ..close(),
      _fill(const Color(0xFFB3273F)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-10, 2)
        ..quadraticBezierTo(-11, 11, -4, 14),
      _stroke(_snow.withValues(alpha: 0.3), 2),
    );
    canvas.drawLine(const Offset(-10, -13), const Offset(10, -13),
        _stroke(const Color(0xFFFFD166), 3.4));
  });
}

void drawCocoaMug(Canvas canvas, Offset center, {double scale = 1}) {
  _transformed(canvas, center, scale, 0, () {
    canvas.drawCircle(const Offset(12, 3), 6, _stroke(_berry, 3.4));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-12, -8, 24, 23),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
        bottomLeft: const Radius.circular(8),
        bottomRight: const Radius.circular(8),
      ),
      _fill(_berry),
    );
    drawSnowflake(canvas, const Offset(0, 4), 5.5, _snow);
    canvas.drawOval(
      const Rect.fromLTWH(-12, -11, 24, 7),
      _fill(const Color(0xFF6F4430)),
    );
    for (final marshmallow in const [
      Rect.fromLTWH(-7, -13, 7, 5.5),
      Rect.fromLTWH(1, -12, 6.5, 5),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(marshmallow, const Radius.circular(2)),
        _fill(_snow),
      );
    }
    final steam = _stroke(_iceBlue.withValues(alpha: 0.75), 1.8);
    for (final x in const [-5.0, 4.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, -17)
          ..cubicTo(x - 4, -21, x + 4, -24, x, -29),
        steam,
      );
    }
  });
}

/// Row of irregular icicles hanging from a snowy lip at [top].
void drawIcicles(
  Canvas canvas, {
  required double left,
  required double right,
  required double top,
  required double maxLength,
  double opacity = 1,
}) {
  const lengths = [0.55, 0.9, 0.4, 0.7, 1.0, 0.45, 0.8, 0.35];
  final ice = Path();
  final shine = Path();
  var x = left;
  for (var i = 0; x < right; i++) {
    final length = maxLength * lengths[i % lengths.length];
    final width = 7 + 4 * lengths[(i + 3) % lengths.length];
    ice
      ..moveTo(x, top)
      ..quadraticBezierTo(
          x + width * 0.42, top + length * 0.5, x + width / 2, top + length)
      ..quadraticBezierTo(x + width * 0.58, top + length * 0.5, x + width, top)
      ..close();
    shine
      ..moveTo(x + width * 0.42, top + 2)
      ..lineTo(x + width * 0.48, top + length * 0.55);
    x += width;
  }
  canvas.drawPath(
    ice,
    Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.linear(
        Offset(0, top),
        Offset(0, top + maxLength),
        [
          _snow.withValues(alpha: 0.95 * opacity),
          _iceBlue.withValues(alpha: 0.7 * opacity),
        ],
      ),
  );
  canvas.drawPath(shine, _stroke(_snow.withValues(alpha: 0.8 * opacity), 1));
}

/// Wavy translucent northern-lights curtain.
void drawAurora(
  Canvas canvas,
  Size size, {
  required double phase, // radians
  required double top,
  required double height,
  required double opacity,
}) {
  const colors = [Color(0xFF5EEAD4), Color(0xFF818CF8), Color(0xFF86EFAC)];
  const steps = 20;
  for (var band = 0; band < colors.length; band++) {
    final clear = colors[band].withValues(alpha: 0);
    final glow = colors[band].withValues(alpha: opacity);
    final points = <Offset>[];
    final tints = <Color>[];
    final indices = <int>[];
    // Three rows of vertices (clear, glowing, clear) give soft edges cheaply.
    for (var i = 0; i <= steps; i++) {
      final u = i / steps;
      final x = u * size.width;
      final y = top +
          height * 0.18 * band +
          math.sin(u * math.pi * 2.2 + phase + band * 1.9) * height * 0.16 +
          math.sin(u * math.pi * 5 - phase + band) * height * 0.05;
      points.addAll([
        Offset(x, y),
        Offset(x, y + height * 0.2),
        Offset(x, y + height * 0.65),
      ]);
      tints.addAll([clear, glow, clear]);
      if (i == steps) break;
      for (final row in const [0, 1]) {
        final a = i * 3 + row;
        indices.addAll([a, a + 1, a + 3, a + 1, a + 4, a + 3]);
      }
    }
    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      points,
      colors: tints,
      indices: indices,
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
  }
}

/// Mountain range with snowy summits, filling down to [baseline].
void drawSnowyRange(
  Canvas canvas, {
  required double width,
  required double baseline,
  required double height,
  required Color rock,
  required Color snow,
  double shift = 0,
}) {
  const peaks = [
    (0.02, 0.55),
    (0.20, 0.92),
    (0.40, 0.62),
    (0.61, 1.0),
    (0.80, 0.68),
    (0.98, 0.86),
  ];
  for (final (px, ph) in peaks) {
    final x = (px + shift) * width;
    final h = height * ph;
    final half = math.max(width * 0.17, h * 0.75);
    final top = baseline - h;
    canvas.drawPath(
      Path()
        ..moveTo(x, top)
        ..lineTo(x + half, baseline)
        ..lineTo(x - half, baseline)
        ..close(),
      _fill(rock),
    );
    // The zig-zag snow line sits about a quarter of the way down the slopes.
    final cap = h * 0.27;
    final capHalf = half * 0.27;
    canvas.drawPath(
      Path()
        ..moveTo(x, top)
        ..lineTo(x + capHalf, top + cap)
        ..lineTo(x + capHalf * 0.4, top + cap * 0.72)
        ..lineTo(x, top + cap * 1.1)
        ..lineTo(x - capHalf * 0.45, top + cap * 0.75)
        ..lineTo(x - capHalf, top + cap)
        ..close(),
      _fill(snow),
    );
  }
}

/// Seeded snowfall. [cycle] loops seamlessly on every whole number, and
/// [drift] shifts the flakes vertically for camera parallax.
void drawSnowfall(
  Canvas canvas,
  Size size, {
  required double cycle,
  required int count,
  required Color color,
  double drift = 0,
  double opacity = 1,
}) {
  final random = math.Random(7);
  final span = size.height + 40;
  for (var i = 0; i < count; i++) {
    final depth = random.nextDouble(); // 0 far .. 1 near
    final baseX = random.nextDouble();
    final baseY = random.nextDouble();
    final phase = random.nextDouble();
    final falls = 2 + (depth * 3).floor();
    final y =
        ((baseY + cycle * falls) * span + drift * (0.3 + depth * 0.7)) % span -
            20;
    final sway = math.sin((cycle * (falls + 2) + phase) * math.pi * 2);
    final x = baseX * size.width + sway * (6 + depth * 12);
    final tint = color.withValues(
      alpha: ((0.3 + depth * 0.45) * opacity).clamp(0.0, 1.0),
    );
    if (i % 7 == 0) {
      drawSnowflake(
        canvas,
        Offset(x, y),
        4.5 + depth * 3.5,
        tint,
        rotation: (cycle * 3 + phase) * math.pi * 2,
      );
    } else {
      canvas.drawCircle(Offset(x, y), 1.1 + depth * 1.9, _fill(tint));
    }
  }
}

void _drawSnowdrift(Canvas canvas, Size size, double height) {
  final w = size.width;
  final h = size.height;
  Path drift(double lift) => Path()
    ..moveTo(0, h)
    ..lineTo(0, h - height - lift)
    ..quadraticBezierTo(
        w * 0.14, h - height * 1.1 - lift, w * 0.3, h - 6 - lift)
    ..lineTo(w * 0.7, h - 6 - lift)
    ..quadraticBezierTo(w * 0.86, h - height * 1.2 - lift, w, h - height - lift)
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(drift(2.5), _fill(_iceBlue));
  canvas.drawPath(drift(0), _fill(_snow));
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------

class _WinterPainter extends CustomPainter {
  const _WinterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 160);
    drawSnowyPine(canvas, const Offset(30, 136), scale: 1.7);
    drawSnowyPine(canvas, const Offset(174, 134), scale: 1.45);
    drawSnowyPine(
      canvas,
      const Offset(104, 124),
      scale: 1.9,
      color: const Color(0xFF3A7F70),
    );
    canvas.drawOval(const Rect.fromLTWH(6, 122, 188, 34), _fill(_iceBlue));
    canvas.drawOval(const Rect.fromLTWH(6, 119, 188, 33), _fill(_snow));
    drawSnowman(canvas, const Offset(64, 96), scale: 1.65);
    drawPenguin(canvas, const Offset(136, 104), scale: 1.4, flap: 0.5);
    drawSnowflake(canvas, const Offset(24, 28), 11, _iceBlue, rotation: 0.2);
    drawSnowflake(canvas, const Offset(172, 34), 13, _snow, rotation: 0.5);
    drawSnowflake(canvas, const Offset(138, 20), 7, _iceBlue);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WinterPainter oldDelegate) => false;
}

class _WinterAmbientPainter extends CustomPainter {
  final Animation<double> progress;
  final bool dark;

  _WinterAmbientPainter({required this.progress, required this.dark})
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress.value;

    if (dark) {
      drawAurora(
        canvas,
        size,
        phase: t * math.pi * 4,
        top: 70,
        height: math.min(size.height * 0.28, 240),
        opacity: 0.12,
      );
    }

    drawSnowfall(
      canvas,
      size,
      cycle: t,
      count: (size.width * size.height / 7500).round().clamp(24, 90),
      color: dark ? _snow : const Color(0xFF4A90C8),
      opacity: dark ? 0.8 : 0.7,
    );
  }

  @override
  bool shouldRepaint(covariant _WinterAmbientPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.dark != dark;
}

class _ParachutePenguinPainter extends CustomPainter {
  final double sway;

  const _ParachutePenguinPainter(this.sway);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(const Offset(0, 18));
    _transformed(canvas, center, 0.62, sway * 0.13, () {
      final lines = _stroke(const Color(0xFF7BA7C9), 1.4);
      for (final x in const [-30.0, -10.0, 10.0, 30.0]) {
        canvas.drawLine(Offset(x, -50), Offset(x.sign * 9, -8), lines);
      }
      const colors = [_berry, _snow, _berry];
      for (var i = 0; i < 3; i++) {
        final left = -31.0 + i * 20.67;
        canvas.drawPath(
          Path()
            ..moveTo(left, -49)
            ..quadraticBezierTo(left * 0.75, -78, 0, -80)
            ..quadraticBezierTo((left + 20.67) * 0.75, -78, left + 20.67, -49)
            ..quadraticBezierTo(left + 10.3, -55, left, -49)
            ..close(),
          _fill(colors[i]),
        );
      }
      drawPenguin(canvas, Offset.zero,
          flap: (0.75 + sway * 0.2).clamp(0.0, 1.0));
    });
  }

  @override
  bool shouldRepaint(covariant _ParachutePenguinPainter oldDelegate) =>
      oldDelegate.sway != sway;
}

class _WinterAppBarPainter extends CustomPainter {
  const _WinterAppBarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    drawSnowyRange(
      canvas,
      width: size.width,
      baseline: size.height,
      height: math.min(size.height * 0.72, 90),
      rock: _iceBlue.withValues(alpha: 0.10),
      snow: _snow.withValues(alpha: 0.24),
    );
    const flakes = [
      (0.05, 0.28, 5.0),
      (0.17, 0.55, 3.5),
      (0.33, 0.2, 4.0),
      (0.64, 0.24, 4.0),
      (0.83, 0.5, 3.5),
      (0.95, 0.22, 5.5),
    ];
    for (final (x, y, radius) in flakes) {
      drawSnowflake(
        canvas,
        Offset(size.width * x, size.height * y),
        radius,
        _snow.withValues(alpha: 0.42),
        rotation: x * 5,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WinterAppBarPainter oldDelegate) => false;
}

class _WinterWallPainter extends CustomPainter {
  final bool dark;

  const _WinterWallPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final opacity = dark ? 0.75 : 0.95;
    final span = size.width * 0.3;
    drawIcicles(canvas,
        left: 0, right: span, top: 0, maxLength: 20, opacity: opacity);
    drawIcicles(canvas,
        left: size.width - span,
        right: size.width,
        top: 0,
        maxLength: 24,
        opacity: opacity);

    _drawSnowdrift(canvas, size, 9);
    drawSnowyPine(canvas, Offset(14, size.height - 8), scale: 0.6);
  }

  @override
  bool shouldRepaint(covariant _WinterWallPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

class _WinterCardCornerPainter extends CustomPainter {
  final int variant;
  final bool dark;

  const _WinterCardCornerPainter({required this.variant, required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final flake = dark ? _iceBlue : const Color(0xFF5BA8DB);
    final corner = Offset(size.width - 22, size.height - 19);
    switch (variant) {
      case 0:
        drawSnowflake(canvas, const Offset(16, 18), 6, flake);
        drawSnowman(canvas, corner, scale: 0.68);
      case 1:
        drawSnowflake(canvas, const Offset(17, 16), 5, flake, rotation: 0.4);
        drawPenguin(canvas, corner, scale: 0.68, flap: 0.3);
      case 2:
        drawSnowflake(canvas, const Offset(44, 30), 17, flake, rotation: 0.15);
        drawSnowflake(canvas, const Offset(16, 16), 6, flake, rotation: 0.5);
        drawSnowflake(canvas, const Offset(17, 46), 4, flake);
      case 3:
        drawSnowyPine(canvas, Offset(size.width - 38, size.height - 4),
            scale: 0.72);
        drawSnowyPine(canvas, Offset(size.width - 17, size.height - 2),
            scale: 0.95, color: const Color(0xFF3A7F70));
        drawSnowflake(canvas, const Offset(12, 14), 5, flake);
      case 4:
        drawCocoaMug(canvas, Offset(size.width - 25, size.height - 18),
            scale: 0.95);
        drawSnowflake(canvas, const Offset(13, 20), 5, flake, rotation: 0.3);
      default:
        drawSnowyPine(canvas, Offset(14, size.height - 4), scale: 0.7);
        drawPenguin(canvas, corner,
            scale: 0.62,
            rotation: 0.14,
            flap: 0.9,
            hatColor: const Color(0xFF2A9D8F));
    }
  }

  @override
  bool shouldRepaint(covariant _WinterCardCornerPainter oldDelegate) =>
      oldDelegate.variant != variant || oldDelegate.dark != dark;
}
