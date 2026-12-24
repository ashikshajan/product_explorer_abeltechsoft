import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/session.dart';
import '../models/user.dart';
import '../services/auth_repository.dart';

enum AuthStatus { checking, signedOut, guest, signedIn }

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._repository});

  final AuthRepository _repository;

  bool _isChecking = true;
  bool _isSigningIn = false;
  Session? _session;
  ApiException? _failure;
  bool _isDisposed = false;

  AuthStatus get status {
    if (_isChecking) return AuthStatus.checking;
    return switch (_session) {
      null => AuthStatus.signedOut,
      GuestSession() => AuthStatus.guest,
      UserSession() => AuthStatus.signedIn,
    };
  }

  User? get user => switch (_session) {
    UserSession(:final user) => user,
    _ => null,
  };

  bool get isSigningIn => _isSigningIn;
  ApiException? get failure => _failure;

  /// Shows the splash for at least [splashDuration].
  Future<void> restoreSession({required Duration splashDuration}) async {
    final minimumWait = Future<void>.delayed(splashDuration);
    final session = await _repository.readSavedSession();
    await minimumWait;
    if (_isDisposed) return;
    _session = session;
    _isChecking = false;
    notifyListeners();
    // No need to wait, the saved user is enough to start.
    if (session is UserSession) unawaited(_refresh(session));
  }

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    if (_isSigningIn) return;
    _isSigningIn = true;
    _failure = null;
    notifyListeners();
    try {
      final session = await _repository.signIn(
        username: username,
        password: password,
      );
      await _repository.saveSession(session);
      _session = session;
      // The login response has no phone number.
      unawaited(_refresh(session));
    } on ApiException catch (error) {
      _failure = error;
    }
    _isSigningIn = false;
    if (!_isDisposed) notifyListeners();
  }

  Future<void> continueAsGuest() async {
    if (_isSigningIn) return;
    const session = GuestSession();
    await _repository.saveSession(session);
    _failure = null;
    _session = session;
    if (!_isDisposed) notifyListeners();
  }

  Future<void> logOut() => _endSession();

  Future<void> _refresh(UserSession session) async {
    try {
      final refreshed = await _repository.refreshSession(session);
      // User may have logged out meanwhile.
      if (_isDisposed || !identical(_session, session)) return;
      _session = refreshed;
      notifyListeners();
      await _repository.saveSession(refreshed);
    } on ApiException catch (error) {
      // Stay logged in when offline.
      if (error.type != ApiErrorType.unauthorized) return;
      if (_isDisposed || !identical(_session, session)) return;
      await _endSession(reason: error);
    }
  }

  Future<void> _endSession({ApiException? reason}) async {
    _session = null;
    _failure = reason;
    await _repository.clearSession();
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
