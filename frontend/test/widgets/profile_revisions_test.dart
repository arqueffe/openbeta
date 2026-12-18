@TestOn('browser')
library;

import 'package:climbing_gym_app/models/profile_models.dart';
import 'package:climbing_gym_app/models/route_models.dart' as models;
import 'package:climbing_gym_app/providers/auth_provider.dart';
import 'package:climbing_gym_app/providers/profile_provider.dart';
import 'package:climbing_gym_app/providers/route_provider.dart';
import 'package:climbing_gym_app/screens/profile_screen.dart';
import 'package:climbing_gym_app/screens/route_detail_screen.dart';
import 'package:climbing_gym_app/generated/l10n/app_localizations.dart';
import 'package:climbing_gym_app/services/cached_api_service.dart';
import 'package:climbing_gym_app/widgets/route_social_actions.dart';
import 'package:climbing_gym_app/widgets/send_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'route_feedback_test.dart' show app;

class ActiveRoutes extends RouteProvider {
  ActiveRoutes(AuthProvider auth) : super(authProvider: auth);

  Set<int> ids = {1, 3};
  bool liked = false;
  bool failLike = false;
  int likeCalls = 0;
  models.Route? detailRoute;
  final List<String> comments = [];

  @override
  models.Route? get selectedRoute => detailRoute;

  @override
  Future<void> loadRoute(int routeId, {bool forceRefresh = false}) async {}

  @override
  Future<void> loadGradeColors() async {}

  @override
  Future<bool> addCommentOptimized(int routeId, String content) async {
    comments.add(content);
    detailRoute = models.Route.fromJson({
      'id': routeId,
      'name': 'Route',
      'likes_count': 2,
      'comments_count': 3 + comments.length,
      'created_at': '2026-10-01',
    });
    notifyListeners();
    return true;
  }

  @override
  Set<int> get activeRouteIds => {...ids};

  @override
  bool get hasLoadedRoutes => true;

  @override
  Future<void> loadRoutes({bool forceRefresh = false}) async {}

  void changeOpening(Set<int> routes) {
    ids = routes;
    notifyListeners();
  }

  @override
  Future<Map<String, dynamic>?> getUserTickStatus(int routeId) async => null;

  @override
  Future<List<models.Project>> getUserProjects() async => [];

  @override
  Future<bool> getUserLikeStatus(int routeId) async => liked;

  @override
  Future<bool> toggleLikeOptimized(int routeId) async {
    likeCalls++;
    if (failLike) return false;
    liked = !liked;
    return true;
  }
}

class ProfileApi extends CachedApiService {
  ProfileApi(AuthProvider auth) : super(authProvider: auth);

  @override
  Future<List<dynamic>> getUserTicks({bool forceRefresh = false}) async => [
        {
          'route_id': 1,
          'route_grade': '6a',
          'lead_send': 1,
          'top_rope_send': 1,
          'lead_attempts': 1,
          'top_rope_attempts': 1,
          'created_at': '2025-01-01',
        },
        {
          'route_id': 2,
          'route_grade': '8a',
          'lead_send': 1,
          'lead_attempts': 4,
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'route_id': 3,
          'route_grade': '7a',
          'lead_attempts': 2,
          'created_at': DateTime.now().toIso8601String(),
        },
      ];

  @override
  Future<List<dynamic>> getUserLikes({bool forceRefresh = false}) async => [
        {'route_id': 1, 'created_at': '2025-01-01'},
        {'route_id': 2, 'created_at': DateTime.now().toIso8601String()},
      ];

  @override
  Future<List<dynamic>> getUserProjects({bool forceRefresh = false}) async => [
        {'route_id': 1, 'created_at': '2025-01-01'},
        {'route_id': 2, 'created_at': DateTime.now().toIso8601String()},
      ];

  @override
  Future<Map<String, dynamic>> getUserStats(
          {bool forceRefresh = false}) async =>
      {'total_comments': 5};
}

void main() {
  late AuthProvider auth;
  late ActiveRoutes routes;
  late ProfileProvider profile;

  setUp(() {
    auth = AuthProvider();
    routes = ActiveRoutes(auth);
    profile = ProfileProvider(
      authProvider: auth,
      routeProvider: routes,
      apiService: ProfileApi(auth),
    );
  });

  tearDown(() {
    profile.dispose();
    routes.dispose();
    auth.dispose();
  });

  test('current opening excludes hidden routes without using creation dates',
      () async {
    await profile.loadProfile();
    expect(profile.filteredTicks.length, 3);
    expect(profile.filteredHardestGrade, '8a');
    await profile.setCurrentOpeningOnly(true);
    expect(profile.filteredTicks.map((tick) => tick.routeId), [1, 3]);
    expect(profile.filteredLeadSends.map((tick) => tick.routeId), [1]);
    expect(profile.filteredLikes.map((like) => like.routeId), [1]);
    expect(profile.filteredProjects.map((project) => project.routeId), [1]);
    expect(profile.filteredHardestGrade, '6a');
    expect(profile.filteredGradeStats.map((stat) => stat.grade), ['6a', '7a']);
    routes.setLaneFilter(99);
    routes.toggleRouteSetterFilter('Nobody');
    expect(profile.filteredTicks.map((tick) => tick.routeId), [1, 3]);
    await profile.setCurrentOpeningOnly(false);
    expect(profile.filteredHardestGrade, '8a');
  });

  test('opening and time filters combine without leaking all-time achievements',
      () async {
    await profile.loadProfile();
    await profile.setCurrentOpeningOnly(true);
    profile.setTimeFilter(ProfileTimeFilter.lastWeek);
    expect(profile.filteredTicks.map((tick) => tick.routeId), [3]);
    expect(profile.filteredHardestGrade, isNull);
    expect(profile.filteredLeadSends, isEmpty);
    expect(profile.filteredLikes, isEmpty);
    expect(profile.filteredProjects, isEmpty);
    profile.setTimeFilter(ProfileTimeFilter.all);
    routes.changeOpening({});
    expect(profile.filteredTicks, isEmpty);
    expect(profile.filteredGradeStats, isEmpty);
    expect(profile.filteredHardestGrade, isNull);
    routes.changeOpening({2});
    expect(profile.filteredTicks.map((tick) => tick.routeId), [2]);
    expect(profile.filteredHardestGrade, '8a');
  });

  for (final width in [320.0, 1100.0]) {
    testWidgets('profile performance and scope filters fit at width $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await profile.loadProfile();
      await profile.setCurrentOpeningOnly(true);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<RouteProvider>.value(value: routes),
          ChangeNotifierProvider<ProfileProvider>.value(value: profile),
        ],
        child: app(const Column(
          children: [
            ProfileFilters(),
            Expanded(child: PerformanceTab()),
          ],
        )),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Ouverture actuelle'), findsOneWidget);
      expect(find.text('Voies réussies'), findsNWidgets(2));
      expect(find.text('8a'), findsNothing);
      expect(find.byIcon(SendBadge.leadIcon), findsOneWidget);
      expect(find.byIcon(SendBadge.topRopeIcon), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(DropdownButtonFormField<bool>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Toutes les ouvertures').last);
      await tester.pumpAndSettle();
      expect(profile.currentOpeningOnly, isFalse);
      expect(profile.filteredHardestGrade, '8a');
      await tester.tap(find.byType(DropdownButtonFormField<bool>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ouverture actuelle').last);
      await tester.pumpAndSettle();
      expect(profile.filteredHardestGrade, '6a');
      await tester.scrollUntilVisible(
        find.text('Statistiques détaillées'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(PerformanceTab),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsNothing);
      await tester.tap(find.text('Statistiques détaillées'));
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'heart and comment actions sit below the route name without a social section',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    routes.detailRoute = models.Route.fromJson({
      'id': 1,
      'name': 'Route',
      'likes_count': 2,
      'comments_count': 3,
      'created_at': '2026-10-01',
    });
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<RouteProvider>.value(value: routes),
      ],
      child: app(const RouteDetailScreen(routeId: 1)),
    ));
    await tester.pumpAndSettle();
    final like = find.byIcon(Icons.favorite_border);
    expect(like, findsOneWidget);
    final socialButtons = find.descendant(
      of: find.byType(RouteSocialActions),
      matching: find.byType(OutlinedButton),
    );
    expect(socialButtons, findsNWidgets(2));
    for (final button in socialButtons.evaluate()) {
      expect(tester.getSize(find.byWidget(button.widget)).height,
          greaterThanOrEqualTo(48));
    }
    final likeCard = find.ancestor(of: like, matching: find.byType(Card));
    expect(find.text('Échanges'), findsNothing);
    expect(find.descendant(of: likeCard, matching: find.text('Route')),
        findsOneWidget);
    expect(tester.getTopLeft(like).dy,
        greaterThan(tester.getBottomLeft(find.text('Route').last).dy));
    expect(find.byIcon(Icons.comment_outlined), findsOneWidget);
    expect(
        find.descendant(
            of: likeCard, matching: find.byIcon(SendBadge.leadIcon)),
        findsNothing);
    expect(find.descendant(of: likeCard, matching: find.text('2')),
        findsOneWidget);
    await tester.tap(like);
    await tester.pumpAndSettle();
    expect(routes.likeCalls, 1);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(RouteSocialActions), matching: find.text('3')),
        findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(RouteSocialActions), matching: find.text('2')),
        findsOneWidget);
    routes.failLike = true;
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(RouteSocialActions), matching: find.text('2')),
        findsOneWidget);
    final l10n =
        AppLocalizations.of(tester.element(find.byType(RouteSocialActions)));
    await tester.tap(find.byIcon(Icons.comment_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(routes.comments, isEmpty);
    await tester.tap(find.byIcon(Icons.comment_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Super voie');
    await tester.tap(find.widgetWithText(TextButton, l10n.addComment));
    await tester.pumpAndSettle();
    expect(routes.comments, ['Super voie']);
    expect(
        find.descendant(
            of: find.byType(RouteSocialActions), matching: find.text('4')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
