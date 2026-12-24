import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/auth_tokens.dart';
import '../models/session.dart';
import '../models/user.dart';

/// https://dummyjson.com/docs/auth
class AuthApiService {
  const AuthApiService(this._client);

  final ApiClient _client;

  Future<UserSession> login({
    required String username,
    required String password,
  }) async {
    try {
      return await _client.post(
        ApiConstants.login,
        body: {'username': username, 'password': password},
        parser: UserSession.fromJson,
      );
    } on ApiException catch (error) {
      // The API returns 400 for wrong credentials.
      if (error.statusCode == 400 || error.statusCode == 401) {
        throw ApiException(
          ApiErrorType.invalidCredentials,
          statusCode: error.statusCode,
        );
      }
      rethrow;
    }
  }

  Future<User> fetchCurrentUser(AuthTokens tokens) => _client.get(
    ApiConstants.currentUser,
    accessToken: tokens.accessToken,
    parser: User.fromJson,
  );

  Future<AuthTokens> refresh(AuthTokens tokens) => _client.post(
    ApiConstants.refreshToken,
    body: {'refreshToken': tokens.refreshToken},
    parser: AuthTokens.fromJson,
  );
}
