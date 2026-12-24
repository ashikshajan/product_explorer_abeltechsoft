import '../../../core/network/api_client.dart';
import 'auth_tokens.dart';
import 'user.dart';

sealed class Session {
  const Session();
}

class GuestSession extends Session {
  const GuestSession();
}

class UserSession extends Session {
  const UserSession({required this.user, required this.tokens});

  factory UserSession.fromJson(JsonMap json) =>
      UserSession(user: User.fromJson(json), tokens: AuthTokens.fromJson(json));

  final User user;
  final AuthTokens tokens;
}
