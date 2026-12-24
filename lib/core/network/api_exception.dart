import 'dart:async';

import 'package:http/http.dart' as http;

import '../constants/app_strings.dart';

enum ApiErrorType {
  noConnection,
  timeout,
  server,
  notFound,
  invalidCredentials,
  unauthorized,
  invalidResponse,
  unknown,
}

class ApiException implements Exception {
  const ApiException(this.type, {this.statusCode});

  factory ApiException.fromStatus(int statusCode) =>
      ApiException(switch (statusCode) {
        401 || 403 => ApiErrorType.unauthorized,
        404 => ApiErrorType.notFound,
        _ => ApiErrorType.server,
      }, statusCode: statusCode);

  factory ApiException.fromError(Object error) => ApiException(switch (error) {
    TimeoutException() => ApiErrorType.timeout,
    http.ClientException() => ApiErrorType.noConnection,
    _ => ApiErrorType.unknown,
  });

  final ApiErrorType type;
  final int? statusCode;

  /// Safe to show to the user.
  String get message => switch (type) {
    ApiErrorType.noConnection => AppStrings.noConnection,
    ApiErrorType.timeout => AppStrings.timeout,
    ApiErrorType.server => AppStrings.serverError,
    ApiErrorType.notFound => AppStrings.notFound,
    ApiErrorType.invalidCredentials => AppStrings.invalidCredentials,
    ApiErrorType.unauthorized => AppStrings.sessionExpired,
    ApiErrorType.invalidResponse => AppStrings.invalidResponse,
    ApiErrorType.unknown => AppStrings.unknownError,
  };

  @override
  String toString() => 'ApiException($type, statusCode: $statusCode)';
}
