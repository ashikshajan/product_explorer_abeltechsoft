import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../app/app_config.dart';
import '../constants/api_constants.dart';
import 'api_exception.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiClient {
  ApiClient({required this._config, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final AppConfiguration _config;
  final http.Client _http;

  Future<T> get<T>(
    String path, {
    required T Function(JsonMap json) parser,
    Map<String, Object>? queryParameters,
    String? accessToken,
  }) {
    final request = _request('GET', path, queryParameters: queryParameters);
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    return _send(request, parser);
  }

  Future<T> post<T>(
    String path, {
    required JsonMap body,
    required T Function(JsonMap json) parser,
  }) {
    final request = _request('POST', path)
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body);
    return _send(request, parser);
  }

  Future<List<T>> getList<T>(
    String path, {
    required T Function(JsonMap json) itemParser,
  }) {
    return _send(
      _request('GET', path),
      (List<dynamic> json) => [
        for (final item in json) itemParser(item as JsonMap),
      ],
    );
  }

  http.Request _request(
    String method,
    String path, {
    Map<String, Object>? queryParameters,
  }) {
    final uri = Uri.parse('${_config.baseUrl}$path').replace(
      queryParameters: queryParameters?.map(
        (name, value) => MapEntry(name, '$value'),
      ),
    );
    return http.Request(method, uri)
      ..headers.addAll(ApiConstants.defaultHeaders);
  }

  Future<T> _send<Body, T>(
    http.Request request,
    T Function(Body json) parser,
  ) async {
    final response = await _fetch(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException.fromStatus(response.statusCode);
    }

    // Bad JSON ends up as a FormatException or TypeError.
    try {
      return parser(jsonDecode(utf8.decode(response.bodyBytes)) as Body);
    } catch (error, stackTrace) {
      debugPrint('Could not parse response: $error\n$stackTrace');
      throw const ApiException(ApiErrorType.invalidResponse);
    }
  }

  Future<http.Response> _fetch(http.Request request) async {
    try {
      final response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(ApiConstants.requestTimeout);
      _log(request, 'status ${response.statusCode}');
      return response;
    } catch (error) {
      _log(request, 'failed: $error');
      throw ApiException.fromError(error);
    }
  }

  /// Don't log headers or bodies, they contain passwords and tokens.
  void _log(http.Request request, String outcome) {
    if (_config.enableLogs) {
      debugPrint('${request.method} ${request.url} → $outcome');
    }
  }
}
