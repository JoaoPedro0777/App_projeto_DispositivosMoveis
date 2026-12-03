import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException ($statusCode): $message';
}

class ApiServiceBase {
  final http.Client _client;

  ApiServiceBase({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final cleanQuery = queryParameters == null
        ? null
        : (Map<String, String>.from(queryParameters)
          ..removeWhere((_, value) => value.trim().isEmpty));

    return Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: (cleanQuery == null || cleanQuery.isEmpty) ? null : cleanQuery,
    );
  }

  Future<dynamic> getJson(String path, [Map<String, String>? queryParameters]) async {
    final response = await _client.get(buildUri(path, queryParameters), headers: _jsonHeaders);
    return _decodeOrThrow(response);
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      buildUri(path),
      headers: _jsonHeaders,
      body: jsonEncode(body),
    );
    return _decodeOrThrow(response);
  }

  Future<dynamic> putJson(String path, Map<String, dynamic> body) async {
    final response = await _client.put(
      buildUri(path),
      headers: _jsonHeaders,
      body: jsonEncode(body),
    );
    return _decodeOrThrow(response);
  }

  Future<void> deleteVoid(String path) async {
    final response = await _client.delete(buildUri(path), headers: _jsonHeaders);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, _extractErrorMessage(response));
    }
  }

  dynamic _decodeOrThrow(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, _extractErrorMessage(response));
    }
    if (response.body.trim().isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  String _extractErrorMessage(http.Response response) {
    if (response.body.trim().isEmpty) {
      return 'Erro na requisição (HTTP ${response.statusCode}).';
    }
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return (decoded['message'] ?? decoded['error'] ?? decoded['detail'] ?? response.body)
            .toString();
      }
      return response.body;
    } catch (_) {
      return response.body;
    }
  }
}