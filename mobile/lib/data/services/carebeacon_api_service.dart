import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';

/// Stateless HTTP service for CareBeacon's FastAPI backend when `API_BASE_URL` is configured.
///
/// Never invents fake backend success when no live server is configured.
class CareBeaconApiService {
  CareBeaconApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _jwtToken;

  bool get isConfigured => AppConfig.hasLiveBackend;

  void setAuthToken(String? token) {
    _jwtToken = token;
  }

  Map<String, String> get _headers => <String, String>{
        'Content-Type': 'application/json',
        if (_jwtToken != null && _jwtToken!.isNotEmpty)
          'Authorization': 'Bearer $_jwtToken',
      };

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (!isConfigured) {
      throw StateError(
        'Backend API_BASE_URL is not configured. Pass --dart-define=API_BASE_URL=http://10.0.2.2:8000 to connect to FastAPI.',
      );
    }
    final response = await _client
        .post(_uri(path), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API error (${response.statusCode}): ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    if (!isConfigured) {
      throw StateError('Backend API_BASE_URL is not configured.');
    }
    final response = await _client
        .get(_uri(path), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API error (${response.statusCode}): ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
