import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/arcade_leaderboard_service.dart';
import '../themes/seasonal_theme.dart';
import '../widgets/arcade_leaderboard_view.dart';
import '../widgets/winter_artwork.dart';

enum HoldType {
  jug,
  crimp,
  sloper,
  volume,
}

class ArcadeHold {
  final int index;
  final Offset worldPos; // x: 0.14..0.86, y: meters
  final HoldType type;
  final Color color;
  final bool hasQuickdraw;
  final bool hasChalkBag;
  bool quickdrawClipped;
  bool chalkCollected;

  /// Holds reachable from here; two of them where the route forks.
  final List<int> nexts = [];
  final bool isHardPath;
  final bool isSummit;
  int gifts;

  ArcadeHold({
    required this.index,
    required this.worldPos,
    required this.type,
    required this.color,
    this.hasQuickdraw = false,
    this.hasChalkBag = false,
    this.quickdrawClipped = false,
    this.chalkCollected = false,
    this.isHardPath = false,
    this.isSummit = false,
    this.gifts = 0,
  });

  /// How far off, in radians, a lunge may be and still latch.
  double get aimTolerance => hitRadius * 2.55 * (isHardPath ? 0.72 : 1);

  double get hitRadius {
    switch (type) {
      case HoldType.jug:
        return 0.135;
      case HoldType.volume:
        return 0.145;
      case HoldType.sloper:
        return 0.115;
      case HoldType.crimp:
        return 0.098;
    }
  }
}

class ChalkParticle {
  Offset pos;
  Offset velocity;
  double life;
  Color color;
  double size;

  ChalkParticle({
    required this.pos,
    required this.velocity,
    required this.life,
    required this.color,
    required this.size,
  });
}

class FallingGift {
  Offset pos;
  Offset velocity;
  double rotation;
  final double spin;
  final int variant;

  FallingGift({
    required this.pos,
    required this.velocity,
    required this.rotation,
    required this.spin,
    required this.variant,
  });
}

enum _ScoreStatus { none, saving, saved, failed, signedOut }

class FloatingPopText {
  String text;
  Offset worldPos;
  double life;
  Color color;

  FloatingPopText({
    required this.text,
    required this.worldPos,
    required this.life,
    required this.color,
  });
}

/// Seasonal look and wording of the game.
///
/// Winter plays by its own rules: carry a bag of gifts up a 30 m wall, choosing
/// between easy paths and harder ones with extra gifts. The other skins keep the
/// endless climb and its separate personal bests.
enum _ArcadeSkin {
  standard(),
  halloween(
    background: Color(0xFF11091C),
    appBar: Color(0xFF1B102E),
    accent: Color(0xFFFF7518),
    wall: [Color(0xFF190E2C), Color(0xFF281542), Color(0xFF12081E)],
    shirt: Color(0xFFFF7518),
  ),
  winter(
    background: Color(0xFF071422),
    appBar: Color(0xFF0F2A47),
    accent: Color(0xFF7DD3FC),
    wall: [Color(0xFF0A1B36), Color(0xFF1C4468), Color(0xFF2F6C8C)],
    shirt: Color(0xFF3A86FF),
    modal: Color(0xFF0F2A47),
    modalBorder: Color(0xFF7DD3FC),
    modalText: Color(0xFFC3DDF0),
    icon: Icons.ac_unit_rounded,
    title: 'Crux Ice Arcade',
    pumpLabel: 'FROST PUMP',
    restLabel: 'THAWING...',
    tip:
        'TAP when your axe aims at a hold! Red paths are harder but have gifts. Slips cost gifts.',
    restPopup: 'WARM JUG!',
    pickupPopup: 'HOT COCOA! -40% PUMP',
    clipPopup: 'ICE SCREW IN! +250',
    catchPopup: 'WHIPPER CAUGHT BY ICE SCREW!',
    slipPopup: 'BLACK ICE! +PUMP',
    pumpedOut: 'Forearms frozen solid!',
    missedOut: 'Missed dyno & frozen solid!',
    gameOverTitle: 'SNOW WHIPPER!',
    retryLabel: 'WARM UP & CLIMB',
  );

  const _ArcadeSkin({
    this.background = const Color(0xFF101824),
    this.appBar = const Color(0xFF162234),
    this.accent = const Color(0xFF2EC4B6),
    this.wall = const [
      Color(0xFF152232),
      Color(0xFF1E3046),
      Color(0xFF101926),
    ],
    this.shirt = const Color(0xFF2EC4B6),
    this.modal = const Color(0xFF1D1330),
    this.modalBorder = const Color(0xFFFF7518),
    this.modalText = const Color(0xFFD4C2FC),
    this.icon = Icons.front_hand_rounded,
    this.title = 'Crux Swing Arcade',
    this.pumpLabel = 'FOREARM PUMP',
    this.restLabel = 'FOREARM PUMP (RESTING)',
    this.tip =
        'TAP ANYWHERE when your hand aims at the next hold! Rest on teal Jugs.',
    this.restPopup = 'JUG REST!',
    this.pickupPopup = 'CHALK UP! -40% PUMP',
    this.clipPopup = 'CLIPPED! +250',
    this.catchPopup = 'WHIPPER CAUGHT BY QUICKDRAW!',
    this.slipPopup = 'SLIP! +PUMP',
    this.pumpedOut = 'Forearms pumped out!',
    this.missedOut = 'Missed dyno & pumped out!',
    this.gameOverTitle = 'WHIPPER!',
    this.retryLabel = 'CHALK UP & CLIMB',
  });

  final Color background;
  final Color appBar;
  final Color accent;
  final List<Color> wall;
  final Color shirt;
  final Color modal;
  final Color modalBorder;
  final Color modalText;
  final IconData icon;
  final String title;
  final String pumpLabel;
  final String restLabel;
  final String tip;
  final String restPopup;
  final String pickupPopup;
  final String clipPopup;
  final String catchPopup;
  final String slipPopup;
  final String pumpedOut;
  final String missedOut;
  final String gameOverTitle;
  final String retryLabel;

  static _ArcadeSkin of(BuildContext context) =>
      switch (SeasonalTheme.of(context)?.id) {
        'halloween' => halloween,
        'winter' => winter,
        _ => standard,
      };
}

/// Secret "Pump & Swing" climbing arcade game (inspired by DK: King of Swing & GIRP).
/// Unlocked by tapping the Crux logo 5 times in the AppBar.
class SecretArcadeScreen extends StatefulWidget {
  final bool? enableTickerOverride;

  /// Defaults to the signed-in climber's leaderboard.
  final ArcadeLeaderboardService? leaderboard;

  const SecretArcadeScreen({
    super.key,
    this.enableTickerOverride,
    this.leaderboard,
  });

  @override
  State<SecretArcadeScreen> createState() => _SecretArcadeScreenState();
}

class _SecretArcadeScreenState extends State<SecretArcadeScreen>
    with SingleTickerProviderStateMixin {
  static const String _bestScoreKey = 'crux_arcade_pump_swing_best_score';
  static const String _bestHeightKey = 'crux_arcade_pump_swing_best_height';

  static const String _bestGiftsKey = 'crux_arcade_winter_best_gifts';

  // Winter gift climb. The server caps scores using the same numbers
  // (Crux_Arcade::MAX_GIFTS), so change them together.
  static const int _startingGifts = 10;
  static const int _forkCount = 5;
  static const int _rowsPerFork = 6; // rows are 1 m apart
  static const int _summitMeters = _forkCount * _rowsPerFork;

  late final Ticker _ticker;
  final FocusNode _focusNode = FocusNode();
  final math.Random _rng = math.Random();

  final List<ArcadeHold> _holds = [];
  final List<ChalkParticle> _particles = [];
  final List<FloatingPopText> _popups = [];

  int _currentHoldIndex = 0;
  int _lastClippedHoldIndex = 0;
  bool _leftHandAnchored = true;

  // Sweeping aim state (-1.15 .. +1.15 radians from vertical)
  double _aimAngle = 0.0;
  double _aimDir = 1.0;

  // Lunge / whipper animation state
  bool _isLunging = false;
  double _lungeProgress = 0.0;
  Offset _lungeStartWorld = Offset.zero;
  Offset _lungeEndWorld = Offset.zero;
  ArcadeHold? _lungeTargetHold;

  double _cameraY = 0.0;
  double _pump = 0.08; // 0.0 (fresh) .. 1.0 (pumped out!)
  int _score = 0;
  int _bestScore = 0;
  double _bestHeight = 0.0;
  int _combo = 0;
  bool _hasSafetyClip = false;
  bool _gameOver = false;
  String _gameOverReason = '';
  Duration? _lastTick;
  double _time = 0; // seconds, drives ambient scenery only
  _ArcadeSkin _skin = _ArcadeSkin.standard;

  final List<FallingGift> _fallingGifts = [];
  int _gifts = _startingGifts;
  int _bestGifts = 0;
  double _climbSeconds = 0;
  bool _started = false;
  bool _paused = false;
  bool _reachedSummit = false;
  _ScoreStatus _scoreStatus = _ScoreStatus.none;
  ArcadeLeaderboard? _board;

  bool get _giftMode => _skin == _ArcadeSkin.winter;

  Duration get _climbTime =>
      Duration(milliseconds: (_climbSeconds * 1000).round());

  ArcadeLeaderboardService? get _leaderboard {
    final service =
        widget.leaderboard ?? context.read<ArcadeLeaderboardService?>();
    return service != null && service.isSignedIn ? service : null;
  }

  @override
  void initState() {
    super.initState();
    _loadBestStats();
    _resetGame();
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final shouldStart = widget.enableTickerOverride ?? !isTest;
    _ticker = createTicker(_onTick);
    if (shouldStart) {
      _ticker.start();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final skin = _ArcadeSkin.of(context);
    final wasGiftMode = _giftMode;
    _skin = skin;
    if (wasGiftMode != _giftMode) _resetGame();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadBestStats() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bestScore = prefs.getInt(_bestScoreKey) ?? 0;
      _bestHeight = prefs.getDouble(_bestHeightKey) ?? 0.0;
      _bestGifts = prefs.getInt(_bestGiftsKey) ?? 0;
    });
  }

  Future<void> _saveBestStats() async {
    final prefs = await SharedPreferences.getInstance();
    if (_giftMode) {
      await prefs.setInt(_bestGiftsKey, _bestGifts);
      return;
    }
    await prefs.setInt(_bestScoreKey, _bestScore);
    await prefs.setDouble(_bestHeightKey, _bestHeight);
  }

  void _resetGame() {
    _holds.clear();
    _particles.clear();
    _popups.clear();
    _fallingGifts.clear();

    // Starting jug at 0.0m
    _holds.add(
      ArcadeHold(
        index: 0,
        worldPos: const Offset(0.5, 0.0),
        type: HoldType.jug,
        color: const Color(0xFF2EC4B6),
      ),
    );

    if (_giftMode) {
      _buildGiftRoute();
    } else {
      for (var i = 1; i <= 35; i++) {
        _appendNextHold();
      }
    }

    _currentHoldIndex = 0;
    _lastClippedHoldIndex = 0;
    _leftHandAnchored = true;
    _aimAngle = 0.0;
    _aimDir = 1.0;
    _isLunging = false;
    _lungeProgress = 0.0;
    _lungeTargetHold = null;
    _cameraY = 0.0;
    _pump = 0.08;
    _score = 0;
    _combo = 0;
    _hasSafetyClip = false;
    _gameOver = false;
    _gameOverReason = '';
    _lastTick = null;
    _gifts = _startingGifts;
    _climbSeconds = 0;
    _started = false;
    _reachedSummit = false;
    _scoreStatus = _ScoreStatus.none;
    _board = null;
  }

  static Color _colorOf(HoldType type) => switch (type) {
        HoldType.jug => const Color(0xFF2EC4B6),
        HoldType.crimp => const Color(0xFFFFBE0B),
        HoldType.sloper => const Color(0xFF9D4EDD),
        HoldType.volume => const Color(0xFFFF7518),
      };

  /// Five sections of: warm-up holds, a fork into an easy and a hard path, and
  /// a rest jug with an ice screw where they meet again. The last one is the
  /// summit.
  void _buildGiftRoute() {
    double jitter(double range) => (_rng.nextDouble() * 2 - 1) * range;

    int add(
      int from,
      double x,
      int row,
      HoldType type, {
      bool hard = false,
      bool rest = false,
      bool cocoa = false,
      int gifts = 0,
    }) {
      final index = _holds.length;
      _holds.add(ArcadeHold(
        index: index,
        worldPos: Offset(x, row.toDouble()),
        type: type,
        color: _colorOf(type),
        isHardPath: hard,
        isSummit: row == _summitMeters,
        hasQuickdraw: rest && row != _summitMeters,
        hasChalkBag: cocoa,
        gifts: gifts,
      ));
      _holds[from].nexts.add(index);
      return index;
    }

    var last = 0;
    for (var section = 0; section < _forkCount; section++) {
      final row = section * _rowsPerFork;
      last = add(last, 0.5 + jitter(0.18), row + 1,
          section.isEven ? HoldType.sloper : HoldType.volume,
          cocoa: section.isOdd);
      last = add(last, 0.5 + jitter(0.03), row + 2, HoldType.jug);

      final side = _rng.nextBool() ? 1 : -1;
      var easy = last;
      var hard = last;
      for (var step = 0; step < 3; step++) {
        easy = add(easy, 0.5 + side * 0.24 + jitter(0.04), row + 3 + step,
            step == 1 ? HoldType.sloper : HoldType.volume,
            cocoa: step == 1 && section.isEven);
        hard = add(hard, 0.5 - side * 0.24 + jitter(0.09), row + 3 + step,
            step == 1 ? HoldType.sloper : HoldType.crimp,
            hard: true, gifts: step == 2 ? 2 : 1);
      }
      last = add(easy, 0.5, row + _rowsPerFork, HoldType.jug, rest: true);
      _holds[hard].nexts.add(last);
    }
  }

  void _appendNextHold() {
    final prev = _holds.last;
    final idx = prev.index + 1;
    final difficulty = (idx / 30.0).clamp(0.0, 1.0);

    // Vertical spacing in meters (0.85m .. 1.25m)
    final dy = 0.88 + _rng.nextDouble() * (0.28 + difficulty * 0.14);
    // Horizontal offset within reach cone
    final maxDx = 0.28 + difficulty * 0.08;
    var dx = (_rng.nextDouble() * 2 - 1) * maxDx;
    if (dx.abs() < 0.07) {
      dx = dx.isNegative ? -0.10 : 0.10;
    }
    final nextX = (prev.worldPos.dx + dx).clamp(0.16, 0.84);
    final nextY = prev.worldPos.dy + dy;

    // Periodic rest jugs every 6 holds; otherwise mix crimps, slopers, volumes
    final HoldType type;
    if (idx % 6 == 0) {
      type = HoldType.jug;
    } else {
      final roll = _rng.nextDouble();
      if (roll < 0.18) {
        type = HoldType.volume;
      } else if (roll < 0.18 + 0.32 * (0.5 + difficulty * 0.5)) {
        type = HoldType.crimp;
      } else if (roll < 0.72) {
        type = HoldType.sloper;
      } else {
        type = HoldType.jug;
      }
    }

    prev.nexts.add(idx);
    _holds.add(
      ArcadeHold(
        index: idx,
        worldPos: Offset(nextX, nextY),
        type: type,
        color: _colorOf(type),
        hasQuickdraw: idx % 5 == 0,
        hasChalkBag: idx % 7 == 3,
      ),
    );
  }

  double get _currentMeters => _holds[_currentHoldIndex].worldPos.dy;

  String _gradeForMeters(double meters) {
    if (meters < 4) return '4c';
    if (meters < 9) return '5b';
    if (meters < 15) return '6a';
    if (meters < 22) return '6b+';
    if (meters < 30) return '6c+';
    if (meters < 40) return '7a+';
    if (meters < 52) return '7c';
    if (meters < 66) return '8a+';
    return '9a';
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null || _paused) return;
    final dt = ((elapsed - prev).inMicroseconds / 1e6).clamp(0.0, 0.05);

    setState(() {
      _time += dt;
      _updateParticlesAndPopups(dt);

      final anchorHold = _holds[_currentHoldIndex];
      // Smoothly pan camera to current hold
      final targetCam = anchorHold.worldPos.dy;
      _cameraY += (targetCam - _cameraY) * (1.0 - math.exp(-7.0 * dt));

      if (_gameOver) return;
      if (_started) _climbSeconds += dt;

      if (_isLunging) {
        _lungeProgress += dt * 4.4;
        if (_lungeProgress >= 1.0) {
          _completeLunge();
        }
        return;
      }

      // Sweep speed scales gently with height and volume boost
      final difficulty = (anchorHold.worldPos.dy / 35.0).clamp(0.0, 1.0);
      final sweepSpeed =
          (1.95 + difficulty * 0.85) * (anchorHold.isHardPath ? 1.2 : 1);
      _aimAngle += _aimDir * sweepSpeed * dt;
      if (_aimAngle >= 1.12) {
        _aimAngle = 1.12;
        _aimDir = -1.0;
      } else if (_aimAngle <= -1.12) {
        _aimAngle = -1.12;
        _aimDir = 1.0;
      }

      // Forearm pump rate depends on the current hold type
      final double pumpRate = switch (anchorHold.type) {
        HoldType.jug => -0.11, // Shake out & recover on jugs!
        HoldType.volume => -0.03,
        HoldType.sloper => 0.11 + difficulty * 0.04,
        HoldType.crimp => 0.16 + difficulty * 0.06,
      };
      _pump = (_pump + pumpRate * dt).clamp(0.0, 1.0);

      if (_pump >= 1.0) {
        _handleFallOrWhipper(_skin.pumpedOut);
      }
    });
  }

  void _updateParticlesAndPopups(double dt) {
    for (final p in _particles) {
      p.pos += p.velocity * dt;
      p.life -= dt * 1.8;
    }
    _particles.removeWhere((p) => p.life <= 0);

    for (final pop in _popups) {
      pop.worldPos = pop.worldPos.translate(0, 0.45 * dt);
      pop.life -= dt * 1.3;
    }
    _popups.removeWhere((pop) => pop.life <= 0);

    for (final gift in _fallingGifts) {
      gift.velocity = gift.velocity.translate(0, -6 * dt);
      gift.pos += gift.velocity * dt;
      gift.rotation += gift.spin * dt;
    }
    _fallingGifts.removeWhere((gift) => gift.pos.dy < _cameraY - 8);
  }

  /// Drops presents out of the bag, ending the climb once it is empty.
  void _loseGifts(int count, Offset worldPos, String reason) {
    final lost = math.min(count, _gifts);
    _gifts -= lost;
    for (var i = 0; i < lost; i++) {
      _fallingGifts.add(FallingGift(
        pos: worldPos,
        velocity: Offset(
          (_rng.nextDouble() - 0.5) * 0.5,
          1.2 + _rng.nextDouble(),
        ),
        rotation: _rng.nextDouble() * math.pi,
        spin: (_rng.nextDouble() - 0.5) * 10,
        variant: _rng.nextInt(4),
      ));
    }
    _popups.add(FloatingPopText(
      text: lost == 1 ? '-1 GIFT' : '-$lost GIFTS',
      worldPos: worldPos.translate(0, 0.5),
      life: 1.3,
      color: const Color(0xFFFF8FA3),
    ));
    if (_gifts == 0) {
      _gameOver = true;
      _gameOverReason = '$reason Your bag is empty.';
    }
  }

  void _finishAtSummit() {
    _reachedSummit = true;
    _gameOver = true;
    _bestGifts = math.max(_bestGifts, _gifts);
    unawaited(_saveBestStats());
    unawaited(_submitScore());
  }

  Future<void> _submitScore() async {
    final service = _leaderboard;
    if (service == null) {
      setState(() => _scoreStatus = _ScoreStatus.signedOut);
      return;
    }
    setState(() => _scoreStatus = _ScoreStatus.saving);
    ArcadeLeaderboard? board;
    final climb = _holds.first; // identifies this attempt after a restart
    try {
      board = await service.submit(gifts: _gifts, time: _climbTime);
    } catch (error) {
      debugPrint('Failed to save arcade score: $error');
    }
    if (!mounted || !identical(climb, _holds.first)) return;
    setState(() {
      _board = board;
      _scoreStatus = board == null ? _ScoreStatus.failed : _ScoreStatus.saved;
    });
  }

  Future<void> _openLeaderboard() async {
    final service = _leaderboard;
    if (service == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Sign in to see the leaderboard.'),
      ));
      return;
    }
    _paused = true;
    await showArcadeLeaderboard(context, service);
    _paused = false;
  }

  void _spawnChalkBurst(Offset worldPos, Color color, {int count = 12}) {
    for (var i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 0.12 + _rng.nextDouble() * 0.35;
      _particles.add(
        ChalkParticle(
          pos: worldPos,
          velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
          life: 0.7 + _rng.nextDouble() * 0.4,
          color: _skin == _ArcadeSkin.winter
              ? Color.lerp(color, Colors.white, 0.7)!
              : color,
          size: 3.0 + _rng.nextDouble() * 3.5,
        ),
      );
    }
  }

  /// Aim needed to go from one hold to another, adjusted for aspect ratio.
  static double _angleBetween(ArcadeHold from, ArcadeHold to) => math.atan2(
        (to.worldPos.dx - from.worldPos.dx) * 1.9,
        to.worldPos.dy - from.worldPos.dy,
      );

  void triggerLunge() {
    if (_gameOver) {
      setState(_resetGame);
      return;
    }
    if (_isLunging) return;

    final current = _holds[_currentHoldIndex];
    // At a fork, go for whichever hold the aim is on.
    ArcadeHold? next;
    var closest = 1.0;
    for (final index in current.nexts) {
      final option = _holds[index];
      final error = (_aimAngle - _angleBetween(current, option)).abs() /
          option.aimTolerance;
      if (error <= closest) {
        closest = error;
        next = option;
      }
    }

    setState(() {
      _started = true;
      _isLunging = true;
      _lungeProgress = 0.0;
      _lungeStartWorld = current.worldPos;

      if (next != null) {
        _lungeTargetHold = next;
        _lungeEndWorld = next.worldPos;
      } else {
        // Missed lunge point in the aimed direction
        _lungeTargetHold = null;
        const reachDist = 0.95;
        _lungeEndWorld = Offset(
          (current.worldPos.dx + math.sin(_aimAngle) * reachDist * 0.45)
              .clamp(0.06, 0.94),
          current.worldPos.dy + math.cos(_aimAngle) * reachDist,
        );
      }
    });
  }

  void _completeLunge() {
    _isLunging = false;
    final target = _lungeTargetHold;
    final current = _holds[_currentHoldIndex];

    if (target != null) {
      // Successful latch!
      final isPerfect = (_aimAngle - _angleBetween(current, target)).abs() <=
          target.hitRadius * 0.95;

      _currentHoldIndex = target.index;
      _leftHandAnchored = !_leftHandAnchored;
      _combo++;

      final basePoints = isPerfect ? 150 : 100;
      final multiplier = math.min(5, 1 + (_combo ~/ 3));
      _score += basePoints * multiplier;

      if (isPerfect) {
        _pump = (_pump - 0.10).clamp(0.0, 1.0);
        _popups.add(
          FloatingPopText(
            text:
                _combo >= 3 && !_giftMode ? 'FLASH x$multiplier!' : 'PERFECT!',
            worldPos: target.worldPos,
            life: 1.0,
            color: const Color(0xFFFFBE0B),
          ),
        );
      } else {
        _pump = (_pump + 0.04).clamp(0.0, 1.0);
      }

      if (target.type == HoldType.jug) {
        _pump = (_pump - 0.24).clamp(0.0, 1.0);
        _popups.add(
          FloatingPopText(
            text: _skin.restPopup,
            worldPos: target.worldPos.translate(0, 0.22),
            life: 1.0,
            color: const Color(0xFF2EC4B6),
          ),
        );
      }

      if (target.hasChalkBag && !target.chalkCollected) {
        target.chalkCollected = true;
        _pump = (_pump - 0.38).clamp(0.0, 1.0);
        _score += 200;
        _popups.add(
          FloatingPopText(
            text: _skin.pickupPopup,
            worldPos: target.worldPos.translate(0, 0.34),
            life: 1.1,
            color: Colors.white,
          ),
        );
      }

      if (target.hasQuickdraw && !target.quickdrawClipped) {
        target.quickdrawClipped = true;
        _lastClippedHoldIndex = target.index;
        _hasSafetyClip = true;
        _score += 250;
        _popups.add(
          FloatingPopText(
            text: _skin.clipPopup,
            worldPos: target.worldPos.translate(0, 0.42),
            life: 1.15,
            color: const Color(0xFF52B788),
          ),
        );
      }

      _spawnChalkBurst(target.worldPos, target.color);

      if (target.gifts > 0) {
        _popups.add(
          FloatingPopText(
            text: target.gifts == 1 ? '+1 GIFT!' : '+${target.gifts} GIFTS!',
            worldPos: target.worldPos.translate(0, 0.52),
            life: 1.3,
            color: const Color(0xFFFFD166),
          ),
        );
        // Taken for good, so falling back never refills a path.
        _gifts += target.gifts;
        target.gifts = 0;
      }
      if (target.isSummit) {
        _finishAtSummit();
        return;
      }
      if (_giftMode) return;

      if (_score > _bestScore) {
        _bestScore = _score;
      }
      if (_currentMeters > _bestHeight) {
        _bestHeight = _currentMeters;
      }
      unawaited(_saveBestStats());

      while (_holds.length < _currentHoldIndex + 20) {
        _appendNextHold();
      }
    } else {
      // Missed the hold!
      _combo = 0;
      _pump = (_pump + 0.24).clamp(0.0, 1.0);
      _spawnChalkBurst(
        _lungeEndWorld,
        const Color(0xFFFF006E),
        count: 8,
      );
      _popups.add(
        FloatingPopText(
          text: _skin.slipPopup,
          worldPos: current.worldPos.translate(0, 0.25),
          life: 0.95,
          color: const Color(0xFFFF006E),
        ),
      );
      if (_giftMode) {
        _loseGifts(1, current.worldPos, 'One slip too many!');
        if (_gameOver) return;
      }
      if (_pump >= 1.0) {
        _handleFallOrWhipper(_skin.missedOut);
      }
    }
  }

  void _handleFallOrWhipper(String reason) {
    if (_giftMode) {
      _loseGifts(3, _holds[_currentHoldIndex].worldPos, reason);
      if (_gameOver) return;
      // Back to the last ice screw, or to base camp before the first one.
      _currentHoldIndex = _lastClippedHoldIndex;
      _hasSafetyClip = false;
      _pump = 0.35;
      _combo = 0;
      return;
    }
    if (_hasSafetyClip && _lastClippedHoldIndex > 0) {
      // Rope catches the climber on the last clipped quickdraw!
      _hasSafetyClip = false;
      _currentHoldIndex = _lastClippedHoldIndex;
      _pump = 0.45;
      _combo = 0;
      final catchHold = _holds[_currentHoldIndex];
      _spawnChalkBurst(catchHold.worldPos, const Color(0xFF52B788), count: 16);
      _popups.add(
        FloatingPopText(
          text: _skin.catchPopup,
          worldPos: catchHold.worldPos.translate(0, 0.3),
          life: 1.4,
          color: const Color(0xFF52B788),
        ),
      );
      return;
    }

    _gameOver = true;
    _gameOverReason = reason;
    if (_score > _bestScore) {
      _bestScore = _score;
    }
    if (_currentMeters > _bestHeight) {
      _bestHeight = _currentMeters;
    }
    unawaited(_saveBestStats());
  }

  @override
  Widget build(BuildContext context) {
    final skin = _skin;
    final meters = _currentMeters;
    final grade = _gradeForMeters(meters);
    final currentHold = _holds[_currentHoldIndex];

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.space ||
                event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.arrowUp)) {
          if (!(_giftMode && _gameOver)) triggerLunge();
        }
      },
      child: Scaffold(
        backgroundColor: skin.background,
        appBar: AppBar(
          backgroundColor: skin.appBar,
          foregroundColor: const Color(0xFFFFF4E6),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                skin.icon,
                color: skin.accent,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  skin.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          actions: [
            if (_giftMode)
              IconButton(
                onPressed: _openLeaderboard,
                tooltip: 'Leaderboard',
                icon: const Icon(Icons.leaderboard_rounded),
              ),
            IconButton(
              onPressed: () => setState(_resetGame),
              tooltip: 'Restart climb',
              icon: const Icon(Icons.replay_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Top HUD bar: Height, Grade, Score, and Forearm Pump Meter
              Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (_giftMode) ...[
                          _StatBadge(
                            icon: Icons.height_rounded,
                            label: '${meters.round()}m',
                            sublabel: 'of ${_summitMeters}m',
                            color: const Color(0xFF2EC4B6),
                          ),
                          _StatBadge(
                            icon: Icons.card_giftcard_rounded,
                            label: '$_gifts gifts',
                            sublabel: 'Best $_bestGifts',
                            color: const Color(0xFFFFBE0B),
                          ),
                          _StatBadge(
                            icon: Icons.timer_outlined,
                            label: formatClimbTime(_climbTime),
                            sublabel: 'Time',
                            color: const Color(0xFF7DD3FC),
                          ),
                        ] else ...[
                          _StatBadge(
                            icon: Icons.height_rounded,
                            label: '${meters.toStringAsFixed(1)}m',
                            sublabel: 'Best ${_bestHeight.toStringAsFixed(1)}m',
                            color: const Color(0xFF2EC4B6),
                          ),
                          _StatBadge(
                            icon: Icons.terrain_rounded,
                            label: grade,
                            sublabel:
                                _combo > 1 ? '${_combo}x streak' : 'Grade',
                            color: const Color(0xFFFFBE0B),
                          ),
                          _StatBadge(
                            icon: Icons.bolt_rounded,
                            label: '$_score',
                            sublabel: 'PB $_bestScore',
                            color: const Color(0xFFFF7518),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Forearm Pump Bar
                    Row(
                      children: [
                        Icon(
                          Icons.fitness_center_rounded,
                          size: 16,
                          color: _pump > 0.72
                              ? const Color(0xFFFF006E)
                              : const Color(0xFFFFD166),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          currentHold.type == HoldType.jug
                              ? skin.restLabel
                              : skin.pumpLabel,
                          style: const TextStyle(
                            color: Color(0xFFFFF4E6),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              height: 10,
                              child: LinearProgressIndicator(
                                value: _pump,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.12),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _pump < 0.45
                                      ? const Color(0xFF2EC4B6)
                                      : _pump < 0.75
                                          ? const Color(0xFFFFBE0B)
                                          : const Color(0xFFFF006E),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_hasSafetyClip) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF52B788)
                                  .withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFF52B788)),
                            ),
                            child: _giftMode
                                ? const Icon(
                                    Icons.anchor_rounded,
                                    color: Color(0xFF52B788),
                                    size: 12,
                                  )
                                : const Text(
                                    'CLIPPED',
                                    style: TextStyle(
                                      color: Color(0xFF52B788),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Interactive climbing wall game canvas
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: GestureDetector(
                      key: const Key('arcade_tap_area'),
                      behavior: HitTestBehavior.opaque,
                      // The winter results card has its own buttons.
                      onTapDown:
                          _giftMode && _gameOver ? null : (_) => triggerLunge(),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PumpSwingWallPainter(
                                holds: _holds,
                                currentHoldIndex: _currentHoldIndex,
                                leftHandAnchored: _leftHandAnchored,
                                aimAngle: _aimAngle,
                                isLunging: _isLunging,
                                lungeProgress: _lungeProgress,
                                lungeStartWorld: _lungeStartWorld,
                                lungeEndWorld: _lungeEndWorld,
                                cameraY: _cameraY,
                                pump: _pump,
                                hasSafetyClip: _hasSafetyClip,
                                lastClippedHoldIndex: _lastClippedHoldIndex,
                                particles: _particles,
                                popups: _popups,
                                gifts: _gifts,
                                fallingGifts: _fallingGifts,
                                skin: skin,
                                time: _time,
                              ),
                            ),
                          ),
                          // Legend / tip footer when active
                          if (!_gameOver)
                            Positioned(
                              bottom: 12,
                              left: 12,
                              right: 12,
                              child: IgnorePointer(
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                      ),
                                    ),
                                    child: Text(
                                      skin.tip,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFFFF4E6),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_gameOver && _giftMode) _buildGiftResults(),
                          // Game Over modal card
                          if (_gameOver && !_giftMode)
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.68),
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(24),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(maxWidth: 340),
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: skin.modal,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: skin.modalBorder,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.sports_handball_rounded,
                                        color: Color(0xFFFFBE0B),
                                        size: 44,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        skin.gameOverTitle,
                                        style: const TextStyle(
                                          color: Color(0xFFFFF4E6),
                                          fontSize: 24,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _gameOverReason,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: skin.modalText,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Height: ${meters.toStringAsFixed(1)}m ($grade)  •  Score: $_score',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFFFBE0B),
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Personal Best: ${_bestHeight.toStringAsFixed(1)}m  •  $_bestScore pts',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFF2EC4B6),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      ElevatedButton.icon(
                                        onPressed: () => setState(_resetGame),
                                        icon: const Icon(Icons.replay_rounded),
                                        label: Text(skin.retryLabel),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGiftResults() => Positioned.fill(
        child: ColoredBox(
          color: Colors.black.withValues(alpha: _reachedSummit ? 0.45 : 0.68),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _skin.modal,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _skin.modalBorder, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 84,
                      height: 66,
                      child: WinterArtwork(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _reachedSummit ? 'SUMMIT!' : _skin.gameOverTitle,
                      style: const TextStyle(
                        color: Color(0xFFFFF4E6),
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _reachedSummit
                          ? '$_gifts gifts delivered in ${formatClimbTime(_climbTime)}'
                          : _gameOverReason,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _skin.modalText, fontSize: 15),
                    ),
                    const SizedBox(height: 14),
                    _buildRanking(),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => setState(_resetGame),
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(_skin.retryLabel),
                    ),
                    TextButton.icon(
                      onPressed: _openLeaderboard,
                      icon: const Icon(Icons.leaderboard_rounded),
                      label: const Text('Leaderboard'),
                      style: TextButton.styleFrom(
                        foregroundColor: _skin.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildRanking() {
    final style = TextStyle(color: _skin.modalText, fontSize: 13);
    switch (_scoreStatus) {
      case _ScoreStatus.none:
        return Text(
          'Got to ${_currentMeters.round()}m of ${_summitMeters}m. '
          'Only gifts carried to the top count.',
          textAlign: TextAlign.center,
          style: style,
        );
      case _ScoreStatus.saving:
        return const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        );
      case _ScoreStatus.saved:
        return ArcadeRankSummary(board: _board!);
      case _ScoreStatus.failed:
        return Column(
          children: [
            Text("Couldn't save your score.", style: style),
            TextButton(
              onPressed: _submitScore,
              child: Text('Try again', style: TextStyle(color: _skin.accent)),
            ),
          ],
        );
      case _ScoreStatus.signedOut:
        return Text(
          'Sign in to get on the leaderboard.',
          textAlign: TextAlign.center,
          style: style,
        );
    }
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFFFF4E6),
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
            Text(
              sublabel,
              style: TextStyle(
                color: color.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PumpSwingWallPainter extends CustomPainter {
  final List<ArcadeHold> holds;
  final int currentHoldIndex;
  final bool leftHandAnchored;
  final double aimAngle;
  final bool isLunging;
  final double lungeProgress;
  final Offset lungeStartWorld;
  final Offset lungeEndWorld;
  final double cameraY;
  final double pump;
  final bool hasSafetyClip;
  final int lastClippedHoldIndex;
  final List<ChalkParticle> particles;
  final List<FloatingPopText> popups;
  final int gifts;
  final List<FallingGift> fallingGifts;
  final _ArcadeSkin skin;
  final double time;

  _PumpSwingWallPainter({
    required this.holds,
    required this.currentHoldIndex,
    required this.leftHandAnchored,
    required this.aimAngle,
    required this.isLunging,
    required this.lungeProgress,
    required this.lungeStartWorld,
    required this.lungeEndWorld,
    required this.cameraY,
    required this.pump,
    required this.hasSafetyClip,
    required this.lastClippedHoldIndex,
    required this.particles,
    required this.popups,
    required this.gifts,
    required this.fallingGifts,
    required this.skin,
    required this.time,
  });

  bool get isHalloween => skin == _ArcadeSkin.halloween;
  bool get isWinter => skin == _ArcadeSkin.winter;

  @override
  void paint(Canvas canvas, Size size) {
    const pixelsPerMeter = 112.0;

    Offset worldToScreen(Offset world) {
      final sx = world.dx * size.width;
      final sy = size.height * 0.68 - (world.dy - cameraY) * pixelsPerMeter;
      return Offset(sx, sy);
    }

    // 1. Background climbing wall panels & bolt holes
    final bgGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: skin.wall,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = bgGrad.createShader(Offset.zero & size),
    );

    if (isWinter) _drawWinterBackdrop(canvas, size, pixelsPerMeter);

    final panelPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final panelOffset = (cameraY * pixelsPerMeter) % 120;
    for (double y = -120; y < size.height + 120; y += 120) {
      final py = y + panelOffset;
      canvas.drawLine(Offset(0, py), Offset(size.width, py + 28), panelPaint);
      canvas.drawLine(
        Offset(size.width * 0.32, py),
        Offset(size.width * 0.62, py + 120),
        panelPaint,
      );
    }

    if (isWinter) {
      _drawWinterGround(canvas, size, worldToScreen(Offset.zero).dy + 92);
    }

    // 2. Dashed route line connecting consecutive holds
    final routeLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.13)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final visible = [
      for (final hold in holds)
        if (worldToScreen(hold.worldPos).dy > -160 &&
            worldToScreen(hold.worldPos).dy < size.height + 160)
          hold,
    ];
    final hardLinePaint = Paint()
      ..color = const Color(0xFFFF6B81).withValues(alpha: 0.75)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final hold in visible) {
      for (final next in hold.nexts) {
        final a = worldToScreen(hold.worldPos);
        final b = worldToScreen(holds[next].worldPos);
        if (hold.isHardPath || holds[next].isHardPath) {
          for (var step = 0; step < 8; step++) {
            canvas.drawLine(Offset.lerp(a, b, step / 8)!,
                Offset.lerp(a, b, (step + 0.5) / 8)!, hardLinePaint);
          }
        } else {
          canvas.drawLine(a, b, routeLinePaint);
        }
      }
      if (hold.isSummit) {
        _drawSummit(canvas, size, worldToScreen(hold.worldPos));
      }
    }

    // 3. Draw holds, quickdraws, and chalk bags
    final reachable = holds[currentHoldIndex].nexts;
    for (final hold in visible) {
      final pos = worldToScreen(hold.worldPos);
      final isNext = reachable.contains(hold.index);

      if (isNext) {
        // Target halo around the next hold
        canvas.drawCircle(
          pos,
          hold.hitRadius * size.width * 0.65,
          Paint()
            ..color = const Color(0xFFFFBE0B).withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }

      // Quickdraw beside the hold
      if (hold.hasQuickdraw) {
        final qPos = pos + const Offset(28, 6);
        canvas.drawLine(
          pos + const Offset(16, -4),
          qPos,
          Paint()
            ..color = hold.quickdrawClipped
                ? const Color(0xFF52B788)
                : const Color(0xFFB0BEC5)
            ..strokeWidth = 3.5,
        );
        canvas.drawOval(
          Rect.fromCenter(
              center: qPos + const Offset(0, 8), width: 10, height: 14),
          Paint()
            ..color = hold.quickdrawClipped
                ? const Color(0xFF52B788)
                : const Color(0xFFCFD8DC)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }

      // Floating chalk bag pickup
      if (hold.hasChalkBag && !hold.chalkCollected) {
        final cPos = pos + const Offset(-30, -8);
        if (isWinter) {
          drawCocoaMug(canvas, cPos + const Offset(-6, 0), scale: 0.72);
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: cPos, width: 14, height: 16),
              const Radius.circular(5),
            ),
            Paint()..color = const Color(0xFFFFF4E6),
          );
          canvas.drawLine(
            cPos + const Offset(-6, -4),
            cPos + const Offset(6, -4),
            Paint()
              ..color = const Color(0xFFFF7518)
              ..strokeWidth = 2.2,
          );
        }
      }

      _drawHold(canvas, pos, hold);
      if (isWinter) _drawFrost(canvas, pos, hold);
      for (var i = 0; i < hold.gifts; i++) {
        final bob = math.sin(time * 3 + hold.index + i) * 2;
        drawGift(
          canvas,
          pos + Offset((i - (hold.gifts - 1) / 2) * 22, -24 + bob),
          scale: 0.95,
          variant: hold.index + i,
        );
      }
    }

    // 4. Determine climber anchor / lunge position
    final currentHold = holds[currentHoldIndex];
    final anchorScreen = isLunging
        ? Offset.lerp(
            worldToScreen(lungeStartWorld),
            worldToScreen(lungeEndWorld),
            Curves.easeOutCubic.transform(lungeProgress.clamp(0.0, 1.0)),
          )!
        : worldToScreen(currentHold.worldPos);

    // Draw belay rope if safety clip is active
    if (hasSafetyClip && lastClippedHoldIndex > 0) {
      final clipScreen = worldToScreen(holds[lastClippedHoldIndex].worldPos);
      final ropePaint = Paint()
        ..color = const Color(0xFF52B788).withValues(alpha: 0.7)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        clipScreen,
        anchorScreen + const Offset(0, 28),
        ropePaint,
      );
    }

    // 5. Draw sweeping aim arc and hand reticle when hanging
    if (!isLunging) {
      const reachPixels = 108.0;
      final aimVector = Offset(
        math.sin(aimAngle) * reachPixels,
        -math.cos(aimAngle) * reachPixels,
      );
      final reachEnd = anchorScreen + aimVector;

      // Dashed / glowing reach line
      canvas.drawLine(
        anchorScreen,
        reachEnd,
        Paint()
          ..color = const Color(0xFFFFBE0B).withValues(alpha: 0.85)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      // Reaching hand circle
      if (isWinter) {
        _drawIceAxe(canvas, reachEnd, aimAngle, scale: 1.15);
      } else {
        canvas.drawCircle(
          reachEnd,
          8.5,
          Paint()..color = const Color(0xFFFFF4E6),
        );
      }
      canvas.drawCircle(
        reachEnd,
        12,
        Paint()
          ..color = const Color(0xFFFFBE0B).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // 6. Draw climber character with pump tremor
    final tremor = pump > 0.7 ? math.sin(aimAngle * 25) * 3.5 : 0.0;
    _drawClimber(
      canvas,
      anchorScreen + Offset(tremor, 0),
      aimAngle: aimAngle,
      leftHandAnchored: leftHandAnchored,
      isLunging: isLunging,
      pump: pump,
    );

    // 7. Chalk particles & floating score popups
    for (final p in particles) {
      final sp = worldToScreen(p.pos);
      canvas.drawCircle(
        sp,
        p.size * p.life,
        Paint()..color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0)),
      );
    }

    for (final gift in fallingGifts) {
      drawGift(canvas, worldToScreen(gift.pos),
          rotation: gift.rotation, variant: gift.variant);
    }

    if (isWinter) _drawWinterForeground(canvas, size, pixelsPerMeter);

    for (final pop in popups) {
      final sp = worldToScreen(pop.worldPos);
      final tp = TextPainter(
        text: TextSpan(
          text: pop.text,
          style: TextStyle(
            color: pop.color.withValues(alpha: pop.life.clamp(0.0, 1.0)),
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, sp - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _drawHold(Canvas canvas, Offset pos, ArcadeHold hold) {
    final fill = Paint()..color = hold.color;
    switch (hold.type) {
      case HoldType.jug:
        if (isHalloween && hold.index % 6 == 0 && hold.index > 0) {
          // Cute pumpkin jug during Halloween!
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: pos, width: 48, height: 22),
              const Radius.circular(11),
            ),
            Paint()..color = const Color(0xFFFF7518),
          );
          canvas.drawCircle(
            pos + const Offset(-8, -2),
            3,
            Paint()..color = const Color(0xFFFFF07C),
          );
          canvas.drawCircle(
            pos + const Offset(8, -2),
            3,
            Paint()..color = const Color(0xFFFFF07C),
          );
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: pos, width: 50, height: 20),
              const Radius.circular(10),
            ),
            fill,
          );
        }
        break;
      case HoldType.crimp:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pos, width: 34, height: 10),
            const Radius.circular(3),
          ),
          fill,
        );
        break;
      case HoldType.sloper:
        canvas.drawOval(
          Rect.fromCenter(center: pos, width: 44, height: 18),
          fill,
        );
        break;
      case HoldType.volume:
        final path = Path()
          ..moveTo(pos.dx, pos.dy - 15)
          ..lineTo(pos.dx - 26, pos.dy + 11)
          ..lineTo(pos.dx + 26, pos.dy + 11)
          ..close();
        canvas.drawPath(path, fill);
        break;
    }
  }

  void _drawClimber(
    Canvas canvas,
    Offset anchor, {
    required double aimAngle,
    required bool leftHandAnchored,
    required bool isLunging,
    required double pump,
  }) {
    final swayX = math.sin(aimAngle) * 12;
    final shoulderCenter = anchor + Offset(swayX, 26);
    final hipCenter = shoulderCenter + Offset(swayX * 0.4, 22);

    final limbPaint = Paint()
      ..color = const Color(0xFFFFF4E6)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    // Holding arm from shoulder to hold anchor
    final holdingShoulder =
        shoulderCenter + Offset(leftHandAnchored ? -7 : 7, 0);
    canvas.drawLine(holdingShoulder, anchor, limbPaint);

    // Free aiming arm
    final freeShoulder = shoulderCenter + Offset(leftHandAnchored ? 7 : -7, 0);
    final freeHand = isLunging
        ? anchor + const Offset(0, -8)
        : freeShoulder +
            Offset(math.sin(aimAngle) * 28, -math.cos(aimAngle) * 28);
    canvas.drawLine(freeShoulder, freeHand, limbPaint);

    // Legs
    canvas.drawLine(
      hipCenter + const Offset(-5, 0),
      hipCenter + Offset(-12 + swayX * 0.2, 20),
      limbPaint,
    );
    canvas.drawLine(
      hipCenter + const Offset(5, 0),
      hipCenter + Offset(12 + swayX * 0.2, 18),
      limbPaint,
    );

    if (isWinter) {
      drawGiftSack(canvas, shoulderCenter + Offset(-swayX * 0.3 - 17, 13),
          gifts: gifts);
    }

    // Torso (shifts toward hot pink/red as forearm pump rises)
    final shirtColor = Color.lerp(
      skin.shirt,
      const Color(0xFFFF006E),
      pump,
    )!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: (shoulderCenter + hipCenter) / 2,
          width: 18,
          height: 24,
        ),
        const Radius.circular(7),
      ),
      Paint()..color = shirtColor,
    );

    // Chalk bag on lower back, replaced by the gift sack in winter
    if (!isWinter) {
      canvas.drawCircle(
        hipCenter + const Offset(0, -2),
        4.5,
        Paint()..color = const Color(0xFFFFD166),
      );
    }

    // Climber head
    canvas.drawCircle(
      shoulderCenter + const Offset(0, -12),
      9,
      Paint()..color = const Color(0xFFFFF4E6),
    );

    if (isWinter) {
      _drawIceAxe(canvas, anchor, 0);
      if (isLunging) _drawIceAxe(canvas, freeHand, aimAngle);
      _drawWinterOutfit(canvas, shoulderCenter, swayX);
    }
  }

  // --- Winter skin ---------------------------------------------------------

  void _drawWinterBackdrop(Canvas canvas, Size size, double pixelsPerMeter) {
    final random = math.Random(3);
    for (var i = 0; i < 36; i++) {
      final twinkle = 0.45 + 0.35 * math.sin(time * 1.6 + i * 1.7);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.6,
        ),
        0.7 + random.nextDouble() * 0.9,
        Paint()..color = Colors.white.withValues(alpha: twinkle),
      );
    }
    drawAurora(
      canvas,
      size,
      phase: time * 0.35,
      top: size.height * 0.08,
      height: size.height * 0.4,
      opacity: 0.34,
    );

    // Distant ranges sink slowly as the climber gains height.
    for (final (parallax, height, rock, shift) in const [
      (3.0, 0.42, Color(0xFF24527A), 0.07),
      (6.0, 0.30, Color(0xFF1A3F61), -0.06),
    ]) {
      final baseline =
          size.height + math.min(cameraY * parallax, size.height * 0.22);
      drawSnowyRange(
        canvas,
        width: size.width,
        baseline: baseline,
        height: size.height * height,
        rock: rock,
        snow: const Color(0xFFA9CBE3),
        shift: shift,
      );
    }

    // Frozen pillars on both sides scroll with the wall.
    const step = 90.0;
    final scroll = (cameraY * pixelsPerMeter) % (step * 2);
    for (final left in const [true, false]) {
      final edge = left ? 0.0 : size.width;
      final direction = left ? 1.0 : -1.0;
      final pillar = Path()..moveTo(edge, -step * 3);
      for (var i = -3; i * step < size.height + step * 2; i++) {
        final y = i * step + scroll;
        final depth = (i.isEven == left) ? 20.0 : 9.0;
        pillar
          ..lineTo(edge + direction * depth, y)
          ..lineTo(edge + direction * (depth * 0.45), y + step * 0.55);
      }
      pillar
        ..lineTo(edge, size.height + step * 3)
        ..close();
      canvas.drawPath(
        pillar,
        Paint()..color = const Color(0xFF9BD8F7).withValues(alpha: 0.38),
      );
      canvas.drawPath(
        pillar,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  /// Base camp under the first hold; scrolls away once the climb starts.
  void _drawWinterGround(Canvas canvas, Size size, double y) {
    if (y > size.height + 90) return;
    drawSnowyPine(canvas, Offset(size.width * 0.10, y + 8), scale: 1.5);
    drawSnowyPine(canvas, Offset(size.width * 0.91, y + 8), scale: 1.25);
    drawSnowyPine(canvas, Offset(size.width * 0.78, y + 6), scale: 0.85);
    canvas.drawPath(
      Path()
        ..moveTo(0, y + 2)
        ..quadraticBezierTo(size.width * 0.25, y - 8, size.width * 0.5, y + 4)
        ..quadraticBezierTo(size.width * 0.75, y + 14, size.width, y)
        ..lineTo(size.width, math.max(size.height, y) + 60)
        ..lineTo(0, math.max(size.height, y) + 60)
        ..close(),
      Paint()..color = const Color(0xFFEAF5FC),
    );
    drawSnowman(canvas, Offset(size.width * 0.25, y - 18), scale: 0.95);
  }

  /// Snowy top of the wall, with a tree waiting for its presents.
  void _drawSummit(Canvas canvas, Size size, Offset hold) {
    final y = hold.dy - 26;
    drawSnowyPine(canvas, Offset(size.width * 0.5, y + 4), scale: 2.4);
    drawStar(
        canvas, Offset(size.width * 0.5, y - 118), 11, const Color(0xFFFFD166));
    drawSnowyPine(canvas, Offset(size.width * 0.14, y + 8), scale: 1.3);
    drawSnowyPine(canvas, Offset(size.width * 0.88, y + 8), scale: 1.5);
    canvas.drawPath(
      Path()
        ..moveTo(0, y + 6)
        ..quadraticBezierTo(size.width * 0.25, y - 6, size.width * 0.5, y)
        ..quadraticBezierTo(size.width * 0.75, y - 6, size.width, y + 6)
        ..lineTo(size.width, y + 20)
        ..quadraticBezierTo(size.width * 0.5, y + 12, 0, y + 20)
        ..close(),
      Paint()..color = const Color(0xFFEAF5FC),
    );
    final cheer = (math.sin(time * 7) + 1) / 2;
    drawPenguin(canvas, Offset(size.width * 0.29, y - 18 - cheer * 4),
        scale: 0.8, flap: cheer);
    drawSnowman(canvas, Offset(size.width * 0.72, y - 18), scale: 0.85);
    for (var i = 0; i < 4; i++) {
      drawGift(canvas, Offset(size.width * 0.5 + (i - 1.5) * 24, y - 8),
          variant: i);
    }
  }

  /// Snow cap, icicles and the occasional penguin spectator on a hold.
  void _drawFrost(Canvas canvas, Offset pos, ArcadeHold hold) {
    final (width, top, bottom) = switch (hold.type) {
      HoldType.jug => (44.0, -10.0, 9.0),
      HoldType.crimp => (32.0, -5.0, 4.0),
      HoldType.sloper => (28.0, -8.0, 7.0),
      HoldType.volume => (18.0, -9.0, 11.0),
    };
    drawIcicles(
      canvas,
      left: pos.dx - width * 0.36,
      right: pos.dx + width * 0.2,
      top: pos.dy + bottom,
      maxLength: hold.type == HoldType.crimp ? 13 : 9,
      opacity: 0.85,
    );
    final half = width / 2;
    final y = pos.dy + top;
    canvas.drawPath(
      Path()
        ..moveTo(pos.dx - half, y + 3)
        ..quadraticBezierTo(pos.dx - half * 0.7, y - 5, pos.dx, y - 4)
        ..quadraticBezierTo(pos.dx + half * 0.8, y - 5, pos.dx + half, y + 3)
        ..quadraticBezierTo(
            pos.dx + half * 0.6, y + 7, pos.dx + half * 0.3, y + 2)
        ..quadraticBezierTo(pos.dx, y + 8, pos.dx - half * 0.35, y + 2)
        ..quadraticBezierTo(pos.dx - half * 0.7, y + 7, pos.dx - half, y + 3)
        ..close(),
      Paint()..color = Colors.white,
    );
    // Only cheer from rest jugs that the climber is not hanging from.
    if (hold.hasQuickdraw && hold.index != currentHoldIndex) {
      final cheer = (math.sin(time * 6 + hold.index) + 1) / 2;
      drawPenguin(
        canvas,
        pos + Offset(0, -27 - cheer * 3),
        scale: 0.62,
        flap: cheer,
      );
    }
  }

  void _drawIceAxe(Canvas canvas, Offset head, double angle,
      {double scale = 1}) {
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    canvas.drawLine(
      const Offset(0, 0),
      const Offset(0, 24),
      Paint()
        ..color = const Color(0xFFFFBE0B)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-5, -2)
        ..quadraticBezierTo(7, -6, 15, 5)
        ..quadraticBezierTo(6, 0, -5, 3)
        ..close(),
      Paint()..color = const Color(0xFFE2EDF5),
    );
    canvas.restore();
  }

  void _drawWinterForeground(Canvas canvas, Size size, double pixelsPerMeter) {
    drawSnowfall(
      canvas,
      size,
      cycle: time / 26,
      count: 46,
      color: Colors.white,
      drift: cameraY * pixelsPerMeter,
    );
    // Frost creeps in from the edges as the forearms freeze.
    final frost = ((pump - 0.5) * 2).clamp(0.0, 1.0);
    if (frost > 0) {
      final bounds = Offset.zero & size;
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = RadialGradient(
            radius: 0.85,
            colors: [
              Colors.white.withValues(alpha: 0),
              const Color(0xFFCFE4F5).withValues(alpha: 0.5 * frost),
            ],
            stops: const [0.6, 1],
          ).createShader(bounds),
      );
    }
  }

  void _drawWinterOutfit(Canvas canvas, Offset shoulders, double sway) {
    // Scarf tail trails behind the swing.
    final flutter = math.sin(time * 5) * 3;
    canvas.drawPath(
      Path()
        ..moveTo(shoulders.dx, shoulders.dy - 3)
        ..quadraticBezierTo(
          shoulders.dx - 12 - sway,
          shoulders.dy + flutter,
          shoulders.dx - 21 - sway,
          shoulders.dy + 7 - flutter,
        ),
      Paint()
        ..color = const Color(0xFFD7344F)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5,
    );
    canvas.drawLine(
      shoulders + const Offset(-6, -3),
      shoulders + const Offset(6, -3),
      Paint()
        ..color = const Color(0xFFD7344F)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5,
    );
    drawBeanie(canvas, shoulders + const Offset(0, -18), scale: 0.85);
  }

  @override
  bool shouldRepaint(covariant _PumpSwingWallPainter oldDelegate) => true;
}
