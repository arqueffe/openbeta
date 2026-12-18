import 'dart:async';
import 'dart:convert';

import 'package:climbing_gym_app/generated/l10n/app_localizations.dart';
import 'package:climbing_gym_app/models/route_models.dart' as models;
import 'package:climbing_gym_app/providers/theme_provider.dart';
import 'package:climbing_gym_app/screens/secret_arcade_screen.dart';
import 'package:climbing_gym_app/services/app_appearance_service.dart';
import 'package:climbing_gym_app/themes/seasonal_theme.dart';
import 'package:climbing_gym_app/utils/app_semantic_colors.dart';
import 'package:climbing_gym_app/widgets/custom_app_bar.dart';
import 'package:climbing_gym_app/widgets/grade_chip.dart';
import 'package:climbing_gym_app/widgets/halloween_artwork.dart';
import 'package:climbing_gym_app/widgets/route_card.dart';
import 'package:climbing_gym_app/widgets/winter_artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('backend switch restores the standard theme without changing dark mode',
      () async {
    SharedPreferences.setMockInitialValues({'theme_mode': true});
    var selected = 'halloween';
    final provider = ThemeProvider(
      appearanceService: AppAppearanceService(
        client: MockClient(
            (_) async => http.Response(jsonEncode({'theme': selected}), 200)),
      ),
    );
    addTearDown(provider.dispose);
    await provider.refreshAppearance();
    await Future<void>.delayed(Duration.zero);
    expect(provider.seasonalTheme?.id, 'halloween');
    expect(provider.themeData.brightness, Brightness.dark);
    expect(provider.themeData.extension<AppSemanticColors>(), isNotNull);
    expect(
      provider.themeData.scaffoldBackgroundColor,
      SeasonalTheme.registry['halloween']!.darkPalette.scaffoldBackground,
    );
    expect(
      provider.themeData.appBarTheme.backgroundColor,
      SeasonalTheme.registry['halloween']!.darkPalette.appBarBackground,
    );
    expect(
      provider.themeData.bottomNavigationBarTheme.backgroundColor,
      SeasonalTheme.registry['halloween']!.darkPalette.navBarBackground,
    );
    selected = 'none';
    await provider.refreshAppearance();
    expect(provider.seasonalTheme, isNull);
    final normal = ColorScheme.fromSeed(
      seedColor: const Color(0xFFFCB900),
      brightness: Brightness.dark,
    );
    expect(provider.themeData.colorScheme.primary, normal.primary);
    expect(provider.themeData.appBarTheme.backgroundColor, isNull);
    expect(provider.isDarkMode, isTrue);
    expect(
        (await SharedPreferences.getInstance()).getBool('theme_mode'), isTrue);
    await provider.toggleTheme();
    selected = 'halloween';
    await provider.refreshAppearance();
    expect(provider.isDarkMode, isFalse);
    expect(provider.themeData.brightness, Brightness.light);
    expect(provider.seasonalTheme?.id, 'halloween');
    expect(
      provider.themeData.scaffoldBackgroundColor,
      SeasonalTheme.registry['halloween']!.lightPalette.scaffoldBackground,
    );
    selected = 'future-theme';
    await provider.refreshAppearance();
    expect(provider.seasonalTheme, isNull);
  });

  testWidgets(
      'open apps refresh on resume and poll without overlapping requests',
      (tester) async {
    var selected = 'halloween';
    var requests = 0;
    final provider = ThemeProvider(
      appearanceService: AppAppearanceService(
        client: MockClient((_) async {
          requests++;
          return http.Response(jsonEncode({'theme': selected}), 200);
        }),
      ),
    );
    try {
      await tester.pump();
      expect(provider.seasonalTheme?.id, 'halloween');
      final initial = requests;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(minutes: 2));
      expect(requests, initial);
      selected = 'none';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(requests, initial + 1);
      expect(provider.seasonalTheme, isNull);
      selected = 'halloween';
      await tester.pump(const Duration(minutes: 2));
      expect(provider.seasonalTheme?.id, 'halloween');
    } finally {
      provider.dispose();
    }
  });

  test('pending configuration is deduplicated and safe after disposal',
      () async {
    final response = Completer<http.Response>();
    var requests = 0;
    final provider = ThemeProvider(
      appearanceService: AppAppearanceService(
        client: MockClient((_) {
          requests++;
          return response.future;
        }),
      ),
    );
    final pending = provider.refreshAppearance();
    await Future<void>.delayed(Duration.zero);
    expect(requests, 1);
    provider.dispose();
    response.complete(http.Response('{"theme":"halloween"}', 200));
    await pending;
    expect(provider.seasonalTheme, isNull);
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
          'seasonal UI fits a narrow screen, dark=$dark, text scale=$scale',
          (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({'theme_mode': dark});
        var selected = 'halloween';
        final provider = ThemeProvider(
          appearanceService: AppAppearanceService(
            client: MockClient((_) async =>
                http.Response(jsonEncode({'theme': selected}), 200)),
          ),
        );
        try {
          await provider.refreshAppearance();
          await tester.pump();
          final sampleRoute = models.Route.fromJson({
            'id': 2,
            'name': 'Spooky Slab',
            'grade_name': '6a',
            'color_hex': '#FFFFFF',
            'route_setter': 'Crux',
            'wall_section': 'Dévers',
            'lane': 4,
            'likes_count': 3,
            'comments_count': 1,
            'ticks_count': 5,
            'created_at': '2026-10-30',
          });
          await tester.pumpWidget(AnimatedBuilder(
            animation: provider,
            builder: (context, _) => MaterialApp(
              theme: provider.themeData,
              locale: Locale(dark ? 'en' : 'fr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: SeasonalStage(child: child!),
              ),
              home: Scaffold(
                appBar: const CustomAppBar(title: 'Climbing routes'),
                body: SingleChildScrollView(
                  child: Column(children: [
                    const GradeChip(grade: '6a', gradeColorHex: '#FFFFFF'),
                    RouteCard(
                      route: sampleRoute,
                      onTap: () {},
                    ),
                  ]),
                ),
              ),
            ),
          ));
          await tester.pump();
          expect(find.byType(HalloweenAmbientOverlay), findsOneWidget);
          expect(find.byType(HalloweenAppBarDecoration), findsOneWidget);
          expect(find.byType(HalloweenCardCorner), findsOneWidget);
          expect(
              find.text(
                  dark ? 'Boo-tiful climbs ahead!' : 'Halloween au sommet !'),
              findsNothing);
          expect(tester.takeException(), isNull);
          final element = tester.element(find.byType(GradeChip).first);
          selected = 'none';
          await provider.refreshAppearance();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byType(HalloweenAmbientOverlay), findsNothing);
          expect(find.byType(HalloweenAppBarDecoration), findsNothing);
          expect(find.byType(HalloweenCardCorner), findsNothing);
          expect(tester.element(find.byType(GradeChip).first), same(element));
          expect(
              tester.widget<GradeChip>(find.byType(GradeChip).first).gradeColorHex,
              '#FFFFFF');
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        } finally {
          provider.dispose();
        }
      });
    }
  }

  testWidgets('ambient flying bats and floating ghosts animate smoothly',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 700,
            child: HalloweenAmbientOverlay(enableAnimation: true),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(HalloweenAmbientOverlay), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the AppBar logo 5 times unlocks Crux Swing Arcade',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: CustomAppBar(title: 'Crux'),
          body: SizedBox.expand(),
        ),
      ),
    );

    final logo = find.byKey(const Key('appbar_secret_arcade_logo'));
    expect(logo, findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(logo);
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(SecretArcadeScreen), findsNothing);

    await tester.tap(logo);
    await tester.pumpAndSettle();
    expect(find.byType(SecretArcadeScreen), findsOneWidget);
    expect(find.text('Crux Swing Arcade'), findsOneWidget);

    await tester.tap(find.byKey(const Key('arcade_tap_area')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    testWidgets('winter theme decorates the app, dark=$dark', (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'theme_mode': dark});
      final provider = ThemeProvider(
        appearanceService: AppAppearanceService(
          client: MockClient(
              (_) async => http.Response('{"theme":"winter"}', 200)),
        ),
      );
      try {
        await provider.refreshAppearance();
        await tester.pump();
        expect(provider.seasonalTheme?.id, 'winter');
        await tester.pumpWidget(MaterialApp(
          theme: provider.themeData,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => SeasonalStage(child: child!),
          home: Scaffold(
            appBar: const CustomAppBar(title: 'Climbing routes'),
            body: Column(children: [
              for (var seed = 0; seed < 6; seed++) WinterCardCorner(seed: seed),
              const SizedBox(
                  width: 300, height: 120, child: WinterWallDecoration()),
            ]),
          ),
        ));
        await tester.pump();
        expect(find.byType(WinterAmbientOverlay), findsOneWidget);
        expect(find.byType(WinterAppBarDecoration), findsOneWidget);
        expect(find.byType(WinterArtwork), findsOneWidget);
        expect(find.byType(HalloweenAmbientOverlay), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        provider.dispose();
      }
    });
  }

  testWidgets('winter snowfall animates and honours reduced motion',
      (tester) async {
    Widget app({required bool reduceMotion}) => MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: const WinterAmbientOverlay(enableAnimation: true),
        );
    await tester.pumpWidget(app(reduceMotion: false));
    await tester.pump(const Duration(seconds: 30));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('arcade turns wintery and plays through to game over',
      (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
        extensions: [SeasonalThemeStyle(SeasonalTheme.registry['winter'])],
      ),
      home: const SecretArcadeScreen(enableTickerOverride: true),
    ));
    expect(find.text('Crux Ice Arcade'), findsOneWidget);
    // Keep lunging blindly until the forearms freeze.
    for (var i = 0; i < 3000; i++) {
      if (find.text('SNOW WHIPPER!').evaluate().isNotEmpty) break;
      if (i % 12 == 0) {
        await tester.tap(find.byKey(const Key('arcade_tap_area')));
      }
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(find.text('SNOW WHIPPER!'), findsOneWidget);
    await tester.tap(find.text('WARM UP & CLIMB'));
    await tester.pump();
    expect(find.text('SNOW WHIPPER!'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
