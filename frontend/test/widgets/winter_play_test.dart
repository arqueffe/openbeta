import 'package:climbing_gym_app/generated/l10n/app_localizations.dart';
import 'package:climbing_gym_app/models/profile_models.dart';
import 'package:climbing_gym_app/models/route_models.dart';
import 'package:climbing_gym_app/screens/secret_arcade_screen.dart';
import 'package:climbing_gym_app/services/arcade_leaderboard_service.dart';
import 'package:climbing_gym_app/themes/seasonal_theme.dart';
import 'package:climbing_gym_app/widgets/custom_app_bar.dart';
import 'package:climbing_gym_app/widgets/performance_summary_card.dart';
import 'package:climbing_gym_app/widgets/winter_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const board = ArcadeLeaderboard(
  entries: [
    ArcadeLeaderboardEntry(
        rank: 1, name: 'Anna', gifts: 28, time: Duration(seconds: 61)),
    ArcadeLeaderboardEntry(
        rank: 2,
        name: 'Ben',
        gifts: 20,
        time: Duration(seconds: 75),
        isMe: true),
  ],
  me: ArcadeLeaderboardEntry(
      rank: 2, name: '', gifts: 20, time: Duration(seconds: 75), isMe: true),
  total: 11,
);

class FakeLeaderboard implements ArcadeLeaderboardService {
  int failures;
  final submitted = <int>[];

  FakeLeaderboard({this.failures = 0});

  @override
  bool get isSignedIn => true;

  @override
  Future<ArcadeLeaderboard> load() async => board;

  @override
  Future<ArcadeLeaderboard> submit({
    required int gifts,
    required Duration time,
  }) async {
    submitted.add(gifts);
    if (failures-- > 0) throw Exception('offline');
    return board;
  }
}

ThemeData winterTheme() => ThemeData(
      extensions: [SeasonalThemeStyle(SeasonalTheme.registry['winter'])],
    );

dynamic gamePainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .firstWhere((p) => p.runtimeType.toString() == '_PumpSwingWallPainter');

/// Plays well, choosing the hard or the easy side of every fork.
Future<void> climb(WidgetTester tester, {required bool hard}) async {
  for (var i = 0; i < 20000; i++) {
    if (find.text('SUMMIT!').evaluate().isNotEmpty ||
        find.text('SNOW WHIPPER!').evaluate().isNotEmpty) {
      return;
    }
    final game = gamePainter(tester);
    if (!(game.isLunging as bool)) {
      final holds = game.holds as List<ArcadeHold>;
      final from = holds[game.currentHoldIndex as int];
      final options = from.nexts.map((i) => holds[i]).toList();
      final to = options.firstWhere((h) => h.isHardPath == hard,
          orElse: () => options.first);
      final angle = Offset(to.worldPos.dy - from.worldPos.dy,
              (to.worldPos.dx - from.worldPos.dx) * 1.9)
          .direction;
      if (((game.aimAngle as double) - angle).abs() < 0.06) {
        await tester.tap(find.byKey(const Key('arcade_tap_area')));
      }
    }
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> openGame(WidgetTester tester, FakeLeaderboard fake) async {
    phone(tester);
    await tester.pumpWidget(MaterialApp(
      theme: winterTheme(),
      home: SecretArcadeScreen(enableTickerOverride: true, leaderboard: fake),
    ));
  }

  testWidgets('hard paths bring every gift to a limited summit',
      (tester) async {
    final fake = FakeLeaderboard();
    await openGame(tester, fake);
    await climb(tester, hard: true);
    await tester.pump();
    expect(find.text('SUMMIT!'), findsOneWidget);
    expect(find.text('30m'), findsOneWidget);
    expect(fake.submitted, [30]);
    expect(find.text('#2 of 11'), findsOneWidget);
    expect(find.text('Ahead of 90% of the other climbers'), findsOneWidget);

    await tester.tap(find.text('Leaderboard'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('Ben (you)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('easy paths keep only the starting gifts, saving can be retried',
      (tester) async {
    final fake = FakeLeaderboard(failures: 1);
    await openGame(tester, fake);
    await climb(tester, hard: false);
    await tester.pump();
    expect(fake.submitted, [10]);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(fake.submitted, [10, 10]);
    expect(find.text('#2 of 11'), findsOneWidget);

    await tester.tap(find.text('WARM UP & CLIMB'));
    await tester.pump();
    expect(find.text('10 gifts'), findsOneWidget);
    expect(find.text('0m'), findsOneWidget);
  });

  testWidgets('slips drop gifts until the bag is empty', (tester) async {
    final fake = FakeLeaderboard();
    await openGame(tester, fake);
    for (var i = 0; i < 3000; i++) {
      if (find.text('SNOW WHIPPER!').evaluate().isNotEmpty) break;
      final game = gamePainter(tester);
      // Only let go when the aim is far from every hold.
      if ((game.aimAngle as double).abs() > 1.05) {
        await tester.tap(find.byKey(const Key('arcade_tap_area')));
      }
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(find.text('SNOW WHIPPER!'), findsOneWidget);
    expect(find.text('0 gifts'), findsOneWidget);
    expect(fake.submitted, isEmpty);
    // A stray tap must not skip the results.
    await tester.tapAt(const Offset(160, 700));
    await tester.pump();
    expect(find.text('SNOW WHIPPER!'), findsOneWidget);
  });

  testWidgets('parachuting penguin can be dragged and stays out of the game',
      (tester) async {
    phone(tester);
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: winterTheme(),
      builder: (context, child) => SeasonalStage(child: child!),
      home: Scaffold(
        appBar: const CustomAppBar(title: 'Crux'),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
        ),
      ),
    ));
    await tester.pump();
    final penguin = find.byKey(const Key('winter_parachute_penguin'));
    final before = tester.getCenter(penguin);
    await tester.drag(penguin, const Offset(-120, 150));
    await tester.pump();
    final moved = tester.getCenter(penguin) - before;
    expect(moved.dx, lessThan(-80));
    expect(moved.dy, greaterThan(110));
    await tester.tapAt(const Offset(20, 600));
    expect(taps, 1, reason: 'The rest of the overlay must not block taps.');

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('appbar_secret_arcade_logo')));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    expect(find.byType(SecretArcadeScreen), findsOneWidget);
    expect(penguin, findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(penguin, findsOneWidget);
  });

  testWidgets('wall characters throw snowballs and dodge icicles',
      (tester) async {
    var laneTaps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 340,
          height: 240,
          child: Stack(children: [
            Positioned.fill(
              child: GestureDetector(
                  behavior: HitTestBehavior.opaque, onTap: () => laneTaps++),
            ),
            const Positioned.fill(child: WinterWallDecoration()),
          ]),
        ),
      ),
    ));
    dynamic fight() => (tester
                .widgetList<CustomPaint>(find.byType(CustomPaint))
                .map((paint) => paint.painter)
                .firstWhere(
                    (p) => p.runtimeType.toString() == '_SnowballFightPainter')
            as dynamic)
        .fight;
    final penguin = find.byKey(const Key('winter_fighter_penguin'));

    await tester.tap(penguin);
    await tester.pump();
    expect(fight().snowballs, hasLength(1));
    var hit = false;
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      hit = hit || (fight().snowman.splattered as double) > 0;
    }
    expect(hit, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse, reason: 'Idle must be free.');

    await tester.tapAt(tester.getCenter(find.byType(WinterWallDecoration)));
    expect(laneTaps, 1, reason: 'Lanes must stay tappable.');

    final gesture = await tester.startGesture(tester.getCenter(penguin));
    await gesture.moveBy(const Offset(40, -30));
    var icicles = 0, dazed = false;
    for (var i = 0; i < 1500 && !dazed; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      icicles += (fight().icicles as List).length;
      dazed = (fight().penguin.dazed as double) > 0;
    }
    expect(icicles, greaterThan(0));
    expect(dazed, isTrue, reason: 'Standing still must eventually get hit.');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('mascots never cover the performance numbers', (tester) async {
    phone(tester);
    await tester.pumpWidget(MaterialApp(
      theme: winterTheme(),
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: SingleChildScrollView(
          child: PerformanceSummaryCard(
            filteredTicks: <UserTick>[],
            filteredProjects: <Project>[],
          ),
        ),
      ),
    ));
    final mascots = find.byType(WinterCardCorner);
    expect(mascots, findsNWidgets(2));
    for (final mascot in mascots.evaluate()) {
      final area = tester.getRect(find.byWidget(mascot.widget));
      for (final text in find.byType(Text).evaluate()) {
        expect(
            area.overlaps(tester.getRect(find.byWidget(text.widget))), isFalse);
      }
    }
  });
}
