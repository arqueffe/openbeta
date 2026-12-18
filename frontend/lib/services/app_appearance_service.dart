import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class AppAppearanceService {
  final http.Client _client;
  final String _environment;

  AppAppearanceService({http.Client? client, Uri? appUri})
      : _client = client ?? http.Client(),
        _environment = appUri == null
            ? ApiConfig.appearanceEnvironment
            : ApiConfig.appearanceEnvironmentForUri(appUri);

  Future<String> loadTheme() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/app-appearance').replace(
      queryParameters: {'environment': _environment},
    );
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'Cache-Control': 'no-cache',
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw http.ClientException(
          'App appearance request failed (${response.statusCode})', uri);
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> || data['theme'] is! String) {
      throw const FormatException('Invalid app appearance response');
    }
    return data['theme'] as String;
  }

  void dispose() => _client.close();
}
