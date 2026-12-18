import 'package:climbing_gym_app/services/app_appearance_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('appearance uses the deployment path, not query parameters', () async {
    for (final entry in {
      'https://cruxclub.fr/climb_test/?lane=2': 'test',
      'https://cruxclub.fr/climb/?environment=test': 'production',
      'https://cruxclub.fr/climb_test': 'test',
    }.entries) {
      final service = AppAppearanceService(
        appUri: Uri.parse(entry.key),
        client: MockClient((request) async {
          expect(request.url.path, '/wp-json/crux/v1/app-appearance');
          expect(request.url.queryParameters['environment'], entry.value);
          return http.Response('{"theme":"halloween"}', 200);
        }),
      );
      expect(await service.loadTheme(), 'halloween');
      service.dispose();
    }
  });

  test('appearance rejects failed requests and malformed configuration',
      () async {
    for (final response in [
      http.Response('Unavailable', 503),
      http.Response('{"theme":true}', 200),
      http.Response('<html>Not JSON</html>', 200),
    ]) {
      final service = AppAppearanceService(
        client: MockClient((_) async => response),
      );
      await expectLater(service.loadTheme(), throwsException);
      service.dispose();
    }
  });
}
