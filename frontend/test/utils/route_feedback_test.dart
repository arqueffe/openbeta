import 'package:climbing_gym_app/models/route_filter_models.dart';
import 'package:climbing_gym_app/models/route_models.dart';
import 'package:climbing_gym_app/utils/route_filtering.dart';
import 'package:climbing_gym_app/utils/route_response_parsing.dart';
import 'package:climbing_gym_app/utils/route_sorting.dart';
import 'package:flutter_test/flutter_test.dart';

Route route(int id, int lane, String setter, {int grade = 1}) => Route(
      id: id,
      name: 'Route $id',
      gradeId: grade,
      gradeName: grade == 1 ? '5a' : '6a',
      routeSetter: setter,
      wallSection: 'Slab',
      lane: lane,
      holdColorId: 1,
      createdAt: DateTime(2026, 10, id),
      likesCount: 0,
      commentsCount: 0,
      gradeProposalsCount: 0,
      warningsCount: 0,
      ticksCount: 0,
      projectsCount: 0,
    );

void main() {
  final routes = [
    route(1, 10, 'Alice'),
    route(2, 2, 'Bob', grade: 2),
    route(3, 2, 'Alice'),
    route(4, 12, 'Chris'),
  ];

  List<int> filtered({
    Set<String> setters = const {},
    FilterState lead = FilterState.all,
    FilterState topRope = FilterState.all,
    Set<int> lanes = const {},
    bool gradeRange = false,
  }) =>
      applyRouteFilters(
        routes: routes,
        selectedWallSections: {},
        selectedLaneIds: lanes,
        hasGradeRangeFilter: gradeRange,
        selectedMinGradeIndex: gradeRange ? 0 : null,
        selectedMaxGradeIndex: gradeRange ? 0 : null,
        availableGrades: ['5a', '6a'],
        selectedRouteSetters: setters,
        tickedFilter: lead,
        topRopeFilter: topRope,
        likedFilter: FilterState.all,
        warnedFilter: FilterState.all,
        projectFilter: FilterState.all,
        userTickedRouteIds: {1, 2},
        userTopRopeRouteIds: {2, 3},
        userLikedRouteIds: {},
        userProjectRouteIds: {},
      ).map((route) => route.id).toList();

  test('lane sorting is numeric in both directions with grade tie-breaking',
      () {
    final sorted = [...routes];
    sortRoutesInPlace(sorted, SortOption.laneAsc);
    expect(sorted.map((route) => route.id), [3, 2, 1, 4]);
    sortRoutesInPlace(sorted, SortOption.laneDesc);
    expect(sorted.map((route) => route.id), [4, 1, 3, 2]);
    sortRoutesInPlace(sorted, SortOption.newest);
    expect(sorted.map((route) => route.id), [4, 3, 2, 1]);
  });

  test('multiple setters are ORed, other filters are ANDed', () {
    expect(filtered(setters: {'Alice', 'Bob'}), [1, 2, 3]);
    expect(
      filtered(setters: {'Alice', 'Bob'}, lanes: {2}, gradeRange: true),
      [3],
    );
    expect(filtered(), [1, 2, 3, 4]);
  });

  test('lead and top-rope filters independently support all, only and exclude',
      () {
    expect(filtered(lead: FilterState.only), [1, 2]);
    expect(filtered(lead: FilterState.exclude), [3, 4]);
    expect(filtered(topRope: FilterState.only), [2, 3]);
    expect(filtered(topRope: FilterState.exclude), [1, 4]);
    expect(
      filtered(lead: FilterState.only, topRope: FilterState.only),
      [2],
    );
    expect(
      filtered(lead: FilterState.exclude, topRope: FilterState.only),
      [3],
    );
    expect(
      filtered(lead: FilterState.exclude, topRope: FilterState.exclude),
      [4],
    );
  });

  test('success extraction excludes attempts and accepts API boolean formats',
      () {
    final ticks = [
      {'route_id': '1', 'lead_send': '1', 'top_rope_send': '0'},
      {'route_id': 2, 'lead_send': true, 'top_rope_send': 1},
      {'routeId': '3', 'lead_send': 0, 'top_rope_send': 'true'},
      {'route_id': 4, 'lead_send': false, 'top_rope_attempts': 3},
      {'route_id': 'invalid', 'lead_send': 1, 'top_rope_send': 1},
      null,
    ];
    expect(extractLeadSentTickRouteIds(ticks), {1, 2});
    expect(extractTopRopeSentTickRouteIds(ticks), {2, 3});
  });
}
