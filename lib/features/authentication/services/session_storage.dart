import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../models/auth_tokens.dart';
import '../models/session.dart';
import '../models/user.dart';

/// Tokens go to secure storage, the user to preferences. iOS keeps the
/// keychain after an uninstall, so preferences decide if a session exists.
class SessionStorage {
  const SessionStorage(this._preferences, this._secureStorage);

  static const String _userKey = 'session.user';
  static const String _tokensKey = 'session.tokens';

  final SharedPreferencesAsync _preferences;
  final FlutterSecureStorage _secureStorage;

  Future<Session?> read() async {
    try {
      final userSource = await _preferences.getString(_userKey);
      if (userSource == null) return null;
      final user = jsonDecode(userSource) as JsonMap?;
      if (user == null) return const GuestSession();

      final tokens = await _secureStorage.read(key: _tokensKey);
      if (tokens == null) return null;
      return UserSession(
        user: User.fromJson(user),
        tokens: AuthTokens.fromJson(jsonDecode(tokens) as JsonMap),
      );
    } catch (error) {
      debugPrint('Could not read the saved session: ${error.runtimeType}');
      return null;
    }
  }

  Future<void> save(Session session) async {
    try {
      switch (session) {
        case GuestSession():
          await _preferences.setString(_userKey, jsonEncode(null));
        case UserSession(:final user, :final tokens):
          await _secureStorage.write(
            key: _tokensKey,
            value: jsonEncode(tokens.toJson()),
          );
          await _preferences.setString(_userKey, jsonEncode(user.toJson()));
      }
    } catch (error) {
      debugPrint('Could not save the session: ${error.runtimeType}');
    }
  }

  Future<void> clear() async {
    try {
      await _preferences.remove(_userKey);
    } catch (error) {
      debugPrint('Could not clear the saved user: ${error.runtimeType}');
    }
    try {
      await _secureStorage.delete(key: _tokensKey);
    } catch (error) {
      debugPrint('Could not clear the tokens: ${error.runtimeType}');
    }
  }
}
