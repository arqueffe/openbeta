import '../config/api_config.dart';
import '../providers/auth_provider.dart';
import 'arcade_leaderboard_service.dart';
import 'cached_api_service.dart';

class ApiArcadeLeaderboardService implements ArcadeLeaderboardService {
  final CachedApiService _api;

  ApiArcadeLeaderboardService(AuthProvider auth)
      : _api = CachedApiService(authProvider: auth);

  @override
  bool get isSignedIn => _api.authProvider.isAuthenticated;

  @override
  Future<ArcadeLeaderboard> load() async => _parse(await _api.get(
        '/arcade/leaderboard',
        params: {'environment': ApiConfig.appearanceEnvironment},
        forceRefresh: true,
      ));

  @override
  Future<ArcadeLeaderboard> submit({
    required int gifts,
    required Duration time,
  }) async =>
      _parse(await _api.post('/arcade/scores', {
        'environment': ApiConfig.appearanceEnvironment,
        'gifts': gifts,
        'time_ms': time.inMilliseconds,
      }));

  ArcadeLeaderboard _parse(Map<String, dynamic> response) {
    if (response['success'] != true) {
      throw Exception(response['error'] ?? 'Leaderboard request failed');
    }
    return ArcadeLeaderboard.fromJson(response['data'] as Map<String, dynamic>);
  }
}
