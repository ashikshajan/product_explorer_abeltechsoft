import '../../../core/network/api_exception.dart';
import '../models/session.dart';
import 'auth_api_service.dart';
import 'session_storage.dart';

class AuthRepository {
  const AuthRepository({required this._api, required this._storage});

  final AuthApiService _api;
  final SessionStorage _storage;

  Future<Session?> readSavedSession() => _storage.read();

  Future<void> saveSession(Session session) => _storage.save(session);

  Future<void> clearSession() => _storage.clear();

  Future<UserSession> signIn({
    required String username,
    required String password,
  }) => _api.login(username: username, password: password);

  /// Gets the profile, renewing the token if it has expired.
  Future<UserSession> refreshSession(UserSession session) async {
    var tokens = session.tokens;
    try {
      final user = await _api.fetchCurrentUser(tokens);
      return UserSession(user: user, tokens: tokens);
    } on ApiException catch (error) {
      if (error.type != ApiErrorType.unauthorized) rethrow;
    }
    tokens = await _api.refresh(tokens);
    final user = await _api.fetchCurrentUser(tokens);
    return UserSession(user: user, tokens: tokens);
  }
}
