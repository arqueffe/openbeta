@TestOn('browser')
library;

import 'dart:ui' as ui;
import 'dart:async';

import 'package:climbing_gym_app/generated/l10n/app_localizations.dart';
import 'package:climbing_gym_app/models/profile_models.dart';
import 'package:climbing_gym_app/models/lane_models.dart';
import 'package:climbing_gym_app/models/route_filter_models.dart';
import 'package:climbing_gym_app/models/route_models.dart' as models;
import 'package:climbing_gym_app/models/user_models.dart';
import 'package:climbing_gym_app/providers/auth_provider.dart';
import 'package:climbing_gym_app/providers/route_provider.dart';
import 'package:climbing_gym_app/screens/home_screen.dart';
import 'package:climbing_gym_app/services/cached_api_service.dart';
import 'package:climbing_gym_app/themes/seasonal_theme.dart';
import 'package:climbing_gym_app/utils/app_semantic_colors.dart';
import 'package:climbing_gym_app/widgets/filter_drawer.dart';
import 'package:climbing_gym_app/widgets/grade_chip.dart';
import 'package:climbing_gym_app/widgets/interactive_climbing_wall.dart';
import 'package:climbing_gym_app/widgets/route_card.dart';
import 'package:climbing_gym_app/widgets/route_interactions.dart';
import 'package:climbing_gym_app/widgets/route_social_actions.dart';
import 'package:climbing_gym_app/widgets/halloween_artwork.dart';
import 'package:climbing_gym_app/widgets/send_badge.dart';
import 'package:climbing_gym_app/widgets/ticks_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget app(Widget child, {String locale = 'fr', ThemeData? themeData}) =>
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeData ??
          ThemeData(
            extensions: [
              AppSemanticColors.light(
                  ColorScheme.fromSeed(seedColor: Colors.amber))
            ],
          ),
      home: Scaffold(body: child),
    );

class SetterProvider extends RouteProvider {
  SetterProvider(AuthProvider auth) : super(authProvider: auth);

  @override
  List<String> get routeSetters => ['Alice', 'Bob', 'Chris'];

  @override
  List<Lane> get lanesWithRoutes => [
        Lane(id: 1, name: 'Lane 1', createdAt: DateTime(2026)),
        Lane(id: 12, name: 'Lane 12', createdAt: DateTime(2026)),
      ];
}

class SignedInAuth extends AuthProvider {
  @override
  User get currentUser => User(
        id: 1,
        username: 'climber',
        nickname: 'Climber',
        email: '',
        createdAt: DateTime(2026),
        isActive: true,
        role: 'user',
      );
}

class RouteInteractionApi extends CachedApiService {
  RouteInteractionApi(AuthProvider auth) : super(authProvider: auth);

  final List<String> reads = [];
  final Set<String> sends = {};
  bool liked = false;
  bool project = true;
  bool failWrite = false;
  int commentCount = 0;
  int warningCount = 0;
  int gradeProposalCount = 0;
  Completer<void>? detailGate;

  Map<String, dynamic> route(int id) => {
        'id': id,
        'name': 'Route $id',
        'grade_id': 1,
        'hold_color_id': 1,
        'route_setter': 'Alice',
        'wall_section': 'Slab',
        'lane_id': id,
        'created_at': '2026-10-01',
        'likes_count': 2 + (id == 1 && liked ? 1 : 0),
        'ticks_count': id == 1 && sends.isNotEmpty ? 1 : 0,
        'projects_count': id == 1 && project ? 1 : 0,
        'comments_count': id == 1 ? commentCount : 0,
        'warnings_count': id == 1 ? warningCount : 0,
        'grade_proposals_count': id == 1 ? gradeProposalCount : 0,
      };

  @override
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? params,
    Duration? cacheDuration,
    bool forceRefresh = false,
    bool isPermanentCache = false,
  }) async {
    reads.add(endpoint);
    final tick = {
      'id': 1,
      'route_id': 1,
      'lead_send': sends.contains('lead'),
      'top_rope_send': sends.contains('top_rope'),
    };
    final Object data;
    switch (endpoint) {
      case '/routes':
        data = [route(1), route(2)];
      case '/routes/1':
      case '/routes/2':
        data = route(int.parse(endpoint.split('/').last));
        await detailGate?.future;
      case '/routes/1/ticks/me':
        data = tick;
      case '/routes/1/like-status':
        data = {'liked': liked};
      case '/user/ticks':
        data = [tick];
      case '/user/likes':
        data = [
          if (liked) {'route_id': 1},
        ];
      case '/user/projects':
        data = [
          if (project) {'route_id': 1},
        ];
      case '/grade-definitions':
        data = [
          {'id': 1, 'french_name': '6a', 'color': '#FF0000'},
        ];
      case '/hold-colors':
        data = [
          {'id': 1, 'name': 'White', 'hex_code': '#FFFFFF'},
        ];
      case '/grade-colors':
        data = {'6a': '#FF0000'};
      case '/grades':
        data = ['6a'];
      case '/lanes':
        data = [
          for (final id in [1, 2])
            {'id': id, 'name': 'Lane $id', 'created_at': '2026-10-01'},
        ];
      case '/wall-sections':
        data = ['Slab'];
      default:
        throw UnsupportedError('Unexpected GET $endpoint');
    }
    return {'success': true, 'data': data};
  }

  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    List<String>? invalidatePatterns,
  }) async {
    if (failWrite) {
      throw StateError('Save failed');
    }
    switch (endpoint) {
      case '/routes/1/send':
        sends.add(body['send_type'] as String);
        project = false;
      case '/routes/1/unsend':
        sends.remove(body['send_type']);
      case '/routes/1/like':
        liked = true;
      case '/routes/1/projects':
        project = true;
      case '/routes/1/comments':
        commentCount++;
      case '/routes/1/warnings':
        warningCount++;
      case '/routes/1/grade-proposals':
        gradeProposalCount++;
      default:
        throw UnsupportedError('Unexpected POST $endpoint');
    }
    return {
      'success': true,
      'data': {'success': true},
    };
  }

  @override
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    List<String>? invalidatePatterns,
  }) async {
    if (failWrite) {
      throw StateError('Save failed');
    }
    switch (endpoint) {
      case '/routes/1/unlike':
        liked = false;
      case '/routes/1/projects':
        project = false;
      default:
        throw UnsupportedError('Unexpected DELETE $endpoint');
    }
    return {
      'success': true,
      'data': {'success': true},
    };
  }
}

void main() {
  group('route interaction synchronization', () {
    late SignedInAuth auth;
    late RouteInteractionApi api;
    late RouteProvider routes;

    setUp(() {
      auth = SignedInAuth();
      api = RouteInteractionApi(auth);
      routes = RouteProvider(authProvider: auth, apiService: api);
    });

    tearDown(() {
      routes.dispose();
      auth.dispose();
    });

    for (final style in ['lead', 'top_rope']) {
      test('$style sends and undo update filters without reloading the list',
          () async {
        await routes.loadRoutes();
        final unchanged = routes.routes.firstWhere((route) => route.id == 2);
        final loadingStates = <bool>[];
        routes.addListener(() => loadingStates.add(routes.isLoading));
        if (style == 'lead') {
          routes.setTickedFilter(FilterState.exclude);
        } else {
          routes.setTopRopeFilter(FilterState.exclude);
        }
        api.reads.clear();
        api.detailGate = Completer<void>();
        final saved = routes.markSendOptimized(1, style);
        await Future<void>.delayed(Duration.zero);
        expect(routes.routes.map((route) => route.id), [2]);
        expect(routes.routesForLane(1), isEmpty);
        api.detailGate!.complete();
        expect(await saved, isTrue);
        api.detailGate = null;
        routes.clearAllFilters();
        expect(
            routes.routes.firstWhere((route) => route.id == 1).ticksCount, 1);
        routes.setProjectFilter(FilterState.only);
        expect(routes.routes, isEmpty);
        routes.clearAllFilters();
        final otherStyle = style == 'lead' ? 'top_rope' : 'lead';
        expect(await routes.markSendOptimized(1, otherStyle), isTrue);
        expect(
            routes.routes.firstWhere((route) => route.id == 1).ticksCount, 1);
        expect(await routes.unmarkSendOptimized(1, style), isTrue);
        routes.setTickedFilter(FilterState.only);
        expect(routes.routes.map((route) => route.id),
            style == 'lead' ? isEmpty : [1]);
        routes.setTickedFilter(FilterState.all);
        routes.setTopRopeFilter(FilterState.only);
        expect(routes.routes.map((route) => route.id),
            style == 'top_rope' ? isEmpty : [1]);
        routes.clearAllFilters();
        expect(await routes.unmarkSendOptimized(1, otherStyle), isTrue);
        expect(
            routes.routes.firstWhere((route) => route.id == 1).ticksCount, 0);
        expect(routes.hasUserLeadSentRoute(1), isFalse);
        expect(routes.routes.firstWhere((route) => route.id == 2),
            same(unchanged));
        expect(api.reads, everyElement('/routes/1'));
        expect(loadingStates, everyElement(isFalse));
      });
    }

    test('likes, projects and failed saves update only confirmed memberships',
        () async {
      await routes.loadRoutes();
      routes.setLikedFilter(FilterState.only);
      expect(routes.routes, isEmpty);
      api.reads.clear();
      expect(await routes.toggleLikeOptimized(1), isTrue);
      expect(routes.routes.single.likesCount, 3);
      routes.setLikedFilter(FilterState.exclude);
      expect(routes.routes.map((route) => route.id), [2]);
      expect(await routes.toggleLikeOptimized(1), isTrue);
      expect(routes.routes.firstWhere((route) => route.id == 1).likesCount, 2);
      routes.setLikedFilter(FilterState.all);
      routes.setProjectFilter(FilterState.only);
      expect(routes.routes.map((route) => route.id), [1]);
      expect(await routes.removeProjectOptimized(1), isTrue);
      expect(routes.routes, isEmpty);
      expect(await routes.addProjectOptimized(1), isTrue);
      expect(routes.routes.single.projectsCount, 1);
      api.failWrite = true;
      expect(await routes.removeProjectOptimized(1), isFalse);
      expect(routes.routes.map((route) => route.id), [1]);
      expect(await routes.markSendOptimized(1, 'lead'), isFalse);
      expect(routes.hasUserLeadSentRoute(1), isFalse);
      expect(routes.error, contains('Save failed'));
      expect(api.reads, isNot(contains('/routes')));
      expect(api.reads, isNot(contains('/user/projects')));
    });

    test('comments, warnings and grade proposals update list data and sorting',
        () async {
      await routes.loadRoutes();
      await routes.loadRoute(1);
      final unchanged = routes.routes.firstWhere((route) => route.id == 2);
      routes.setSortOption(SortOption.mostComments);
      api.reads.clear();
      expect(await routes.addCommentOptimized(1, 'Great route'), isTrue);
      expect(routes.routes.first.id, 1);
      expect(routes.routes.first.commentsCount, 1);
      expect(routes.selectedRoute!.commentsCount, 1);
      expect(await routes.proposeGradeOptimized(1, '6b', 'Hard'), isTrue);
      expect(routes.routes.first.gradeProposalsCount, 1);
      routes.setWarnedFilter(FilterState.exclude);
      expect(
          await routes.addWarningOptimized(1, 'other', 'Loose hold'), isTrue);
      expect(routes.routes.map((route) => route.id), [2]);
      expect(routes.selectedRoute!.warningsCount, 1);
      routes.setWarnedFilter(FilterState.only);
      expect(routes.routes.single.id, 1);
      expect(routes.routes.single.warningsCount, 1);
      expect(routes.routesForLane(1).single.id, 1);
      expect(unchanged.commentsCount, 0);
      expect(api.reads, everyElement('/routes/1'));
      expect(routes.isLoading, isFalse);
    });

    test('a delayed refresh cannot overwrite a more recent action', () async {
      await routes.loadRoutes();
      await routes.loadRoute(1);
      final gate = Completer<void>();
      api.detailGate = gate;
      final send = routes.markSendOptimized(1, 'lead');
      await Future<void>.delayed(Duration.zero);
      api.detailGate = null;
      expect(await routes.toggleLikeOptimized(1), isTrue);
      expect(routes.selectedRoute!.likesCount, 3);
      gate.complete();
      expect(await send, isTrue);
      final updated = routes.routes.firstWhere((route) => route.id == 1);
      expect(updated.likesCount, 3);
      expect(updated.ticksCount, 1);
      expect(routes.selectedRoute!.likesCount, 3);
    });

    testWidgets(
        'seasonal decoration scrolls instead of crowding compact screens',
        (tester) async {
      tester.view.physicalSize = const Size(360, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scheme = ColorScheme.fromSeed(seedColor: Colors.deepOrange);
      final theme = ThemeData(
        colorScheme: scheme,
        extensions: [
          AppSemanticColors.light(scheme),
          SeasonalThemeStyle(SeasonalTheme.registry['halloween']),
        ],
      );
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<RouteProvider>.value(value: routes),
        ],
        child: app(const HomeScreen(), themeData: theme),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final list = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(ListView),
      );
      expect(
          find.descendant(
              of: list, matching: find.byType(HalloweenCardCorner)),
          findsWidgets);
      expect(tester.takeException(), isNull);
      final top = tester.getTopLeft(find.byType(RouteCard).first).dy;
      await tester.drag(list, const Offset(0, -180));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
          tester.getTopLeft(find.byType(RouteCard).first).dy, lessThan(top));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final like in [false, true]) {
      testWidgets(
          'returning from a route ${like ? 'like' : 'send'} keeps the list up to date',
          (tester) async {
        tester.view.physicalSize = const Size(600, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        routes.setTickedFilter(FilterState.exclude);
        await tester.pumpWidget(MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<RouteProvider>.value(value: routes),
          ],
          child: app(const HomeScreen()),
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(RouteCard), findsNWidgets(2));
        final resultsList = find.descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(ListView),
        );
        final listElement = tester.element(resultsList);
        await tester.tap(find.text('Route 1'));
        await tester.pumpAndSettle();
        api.reads.clear();
        final interactions = find.byType(RouteInteractions);
        final social = find.byType(RouteSocialActions);
        final interactionState = tester.state(interactions);
        api.detailGate = Completer<void>();
        final button = like
            ? find.descendant(
                of: social,
                matching:
                    find.widgetWithIcon(OutlinedButton, Icons.favorite_border))
            : find.descendant(
                of: interactions,
                matching:
                    find.widgetWithIcon(OutlinedButton, SendBadge.leadIcon));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(tester.state(interactions), same(interactionState));
        api.detailGate!.complete();
        api.detailGate = null;
        await tester.pumpAndSettle();
        expect(tester.state(interactions), same(interactionState));
        if (like) {
          expect(find.descendant(of: social, matching: find.text('3')),
              findsOneWidget);
        }
        final detailContext = tester.element(interactions);
        Navigator.of(detailContext).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(RouteCard), findsNWidgets(like ? 2 : 1));
        expect(tester.element(resultsList), same(listElement));
        if (like) {
          final card = tester.widget<RouteCard>(find.ancestor(
            of: find.text('Route 1'),
            matching: find.byType(RouteCard),
          ));
          expect(
              routes.routes.firstWhere((route) => route.id == 1).likesCount, 3);
          expect(card.route.likesCount, 3);
        } else {
          expect(find.text('Route 1'), findsNothing);
          expect(find.text('Route 2'), findsOneWidget);
        }
        expect(api.reads, isNot(contains('/routes')));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  });

  test('provider tracks multiple setters and clears every interaction filter',
      () {
    final auth = AuthProvider();
    final provider = RouteProvider(authProvider: auth);
    addTearDown(provider.dispose);
    addTearDown(auth.dispose);
    provider.toggleRouteSetterFilter('Alice');
    provider.toggleRouteSetterFilter('Bob');
    expect(provider.selectedRouteSetters, {'Alice', 'Bob'});
    provider.toggleRouteSetterFilter('Alice');
    expect(provider.selectedRouteSetters, {'Bob'});
    provider.setRouteSettersFilter({'Alice', 'Chris'});
    expect(provider.selectedRouteSetters, {'Alice', 'Chris'});
    provider.setTickedFilter(FilterState.only);
    provider.setTopRopeFilter(FilterState.exclude);
    provider.setLikedFilter(FilterState.only);
    provider.setProjectFilter(FilterState.exclude);
    provider.setWarnedFilter(FilterState.only);
    provider.setSortOption(SortOption.laneAsc);
    expect(provider.hasActiveFilters, isTrue);
    provider.clearAllFilters();
    expect(provider.selectedRouteSetters, isEmpty);
    expect(provider.tickedFilter, FilterState.all);
    expect(provider.topRopeFilter, FilterState.all);
    expect(provider.likedFilter, FilterState.all);
    expect(provider.projectFilter, FilterState.all);
    expect(provider.warnedFilter, FilterState.all);
    expect(provider.selectedSort, SortOption.newest);
    expect(provider.hasActiveFilters, isFalse);
  });

  testWidgets('route cards use hold colors and the lead arrow on mobile',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final route = models.Route(
      id: 1,
      name: 'A long climbing route name',
      gradeId: 1,
      gradeName: '6a',
      gradeColor: '#FF0000',
      colorHex: '#FFFFFF',
      routeSetter: 'Alice',
      wallSection: 'Slab',
      lane: 12,
      holdColorId: 1,
      createdAt: DateTime(2026, 10, 1),
      likesCount: 2,
      commentsCount: 1,
      gradeProposalsCount: 0,
      warningsCount: 0,
      ticksCount: 1,
      projectsCount: 0,
    );
    await tester.pumpWidget(app(
      ListView(children: [
        RouteCard(route: route, hasLeadSent: true, onTap: () {}),
      ]),
    ));
    await tester.pumpAndSettle();
    expect(tester.widget<GradeChip>(find.byType(GradeChip)).gradeColorHex,
        '#FFFFFF');
    expect(find.text('Réussie en tête'), findsOneWidget);
    expect(find.byIcon(SendBadge.leadIcon), findsOneWidget);
    expect(find.text('Prises:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile successes use the same badge and hold-colored grades',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final tick = UserTick.fromJson({
      'id': 1,
      'route_id': 12,
      'route_name': 'A long climbing route name',
      'route_grade': '6a',
      'wall_section': 'Slab',
      'top_rope_send': 1,
      'lead_send': 1,
      'lead_attempts': 1,
      'created_at': '2026-10-01',
    });
    await tester.pumpWidget(app(TicksList(
      ticks: [tick],
      routeColors: const {12: '#000000'},
    )));
    await tester.pumpAndSettle();
    expect(tester.widget<GradeChip>(find.byType(GradeChip)).gradeColorHex,
        '#000000');
    expect(find.text('Réussie en tête'), findsOneWidget);
    expect(find.text('Réussie en moulinette'), findsOneWidget);
    expect(find.byIcon(SendBadge.leadIcon), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer supports multiple setters, both sends and warnings last',
      (tester) async {
    tester.view.physicalSize = const Size(500, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = AuthProvider();
    final provider = SetterProvider(auth);
    addTearDown(provider.dispose);
    addTearDown(auth.dispose);
    await tester.pumpWidget(ChangeNotifierProvider<RouteProvider>.value(
      value: provider,
      child: app(const FilterDrawer()),
    ));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(FilterDrawer)));
    expect(find.text('Alice'), findsNothing);
    await tester.tap(find.text(l10n.routeSetter));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bob'));
    await tester.pumpAndSettle();
    expect(provider.selectedRouteSetters, {'Alice', 'Bob'});
    expect(find.text('Voies réussies en tête'), findsOneWidget);
    expect(find.text('Voies réussies en moulinette'), findsOneWidget);
    expect(find.text('Voies cochées'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Voies signalées')).dy,
      greaterThan(tester.getTopLeft(find.text('Voies projet')).dy),
    );
    await tester
        .tap(find.widgetWithText(CheckboxListTile, 'Tous les ouvreurs'));
    await tester.pumpAndSettle();
    expect(provider.selectedRouteSetters, isEmpty);
    await tester.tap(find.text(l10n.routeSetter));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.lane));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, l10n.laneLabel(12)));
    await tester.pumpAndSettle();
    expect(provider.selectedLaneIds, {12});
    await tester.tap(find.text(l10n.lane));
    await tester.pumpAndSettle();
    expect(provider.selectedLaneIds, {12});
    await tester.tap(find.byType(DropdownButtonFormField<SortOption>));
    await tester.pumpAndSettle();
    expect(find.text('Numéro de ligne (croissant)'), findsOneWidget);
    expect(find.text('Numéro de ligne (décroissant)'), findsOneWidget);
    await tester.tap(find.text('Numéro de ligne (croissant)'));
    await tester.pumpAndSettle();
    expect(provider.selectedSort, SortOption.laneAsc);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'unselected wall lanes retain their original unlabelled rendering',
      (tester) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    LanePainter(
      points: const [
        Offset.zero,
        Offset(60, 0),
        Offset(60, 100),
        Offset(0, 100),
      ],
      selectionStrength: 0,
      dimStrength: 0,
      laneId: 12,
      offset: Offset.zero,
    ).paint(canvas, const Size(60, 100));
    final picture = recorder.endRecording();
    final image = await picture.toImage(60, 100);
    final pixels = await image.toByteData();
    expect(pixels, isNotNull);
    var opaquePixels = 0;
    for (var y = 35; y < 65; y++) {
      for (var x = 15; x < 45; x++) {
        if (pixels!.getUint8((y * 60 + x) * 4 + 3) > 200) opaquePixels++;
      }
    }
    expect(opaquePixels, 0);
    image.dispose();
    picture.dispose();
  });

  testWidgets('grade chips keep readable contrast for light and dark holds',
      (tester) async {
    expect(GradeChip.getTextColor(Colors.white), Colors.black);
    expect(GradeChip.getTextColor(Colors.yellow), Colors.black);
    expect(GradeChip.getTextColor(Colors.black), Colors.white);
    await tester.pumpWidget(app(const SendBadge(), locale: 'en'));
    await tester.pumpAndSettle();
    expect(find.text('Lead Sent'), findsOneWidget);
    expect(SendBadge.leadIcon, Icons.trending_up);
    expect(SendBadge.topRopeIcon, Icons.vertical_align_top);
  });
}
