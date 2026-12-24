import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/core/network/api_exception.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/models/session.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;
  late AuthProvider auth;

  setUp(() {
    resetStorage();
    api = FakeApi();
    auth = AuthProvider(repository: createAuthRepository(api));
  });

  Future<void> restore() async {
    await auth.restoreSession(splashDuration: Duration.zero);
    // Wait for the profile request.
    await pumpEventQueue();
  }

  Future<void> signIn({String password = FakeApi.password}) async {
    await auth.signIn(username: FakeApi.username, password: password);
    await pumpEventQueue();
  }

  Future<UserSession?> savedUserSession() async =>
      await createSessionStorage().read() as UserSession?;

  test('starts signed out without a saved session', () async {
    expect(auth.status, AuthStatus.checking);
    await restore();
    expect(auth.status, AuthStatus.signedOut);
    expect(api.authRequests, isEmpty);
  });

  test('signs in, loads the full profile and remembers the user', () async {
    await restore();
    await signIn();
    expect(auth.status, AuthStatus.signedIn);
    expect(auth.user?.displayName, 'Test User');
    expect(auth.user?.phone, '+1 555 0100');
    expect((await savedUserSession())?.tokens.accessToken, 'access-1');

    auth = AuthProvider(repository: createAuthRepository(api));
    await restore();
    expect(auth.status, AuthStatus.signedIn);
  });

  test('keeps tokens out of the unencrypted preferences', () async {
    await signIn();
    final preferences = await SharedPreferencesAsync().getAll();
    expect('$preferences', isNot(contains('access-1')));
    expect('$preferences', isNot(contains('refresh-1')));
  });

  test('reports wrong credentials', () async {
    await restore();
    await signIn(password: 'wrong');
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.failure?.type, ApiErrorType.invalidCredentials);
    expect(auth.isSigningIn, isFalse);
  });

  test('reports a missing connection', () async {
    api.isOffline = true;
    await signIn();
    expect(auth.failure?.type, ApiErrorType.noConnection);
  });

  test('remembers a guest without calling the API', () async {
    await auth.continueAsGuest();
    auth = AuthProvider(repository: createAuthRepository(api));
    await restore();
    expect(auth.status, AuthStatus.guest);
    expect(auth.user, isNull);
    expect(api.authRequests, isEmpty);
  });

  test('renews an expired access token', () async {
    await createSessionStorage().save(userSession(accessToken: 'expired'));
    await restore();
    expect(auth.status, AuthStatus.signedIn);
    expect(api.authRequests, ['/auth/me', '/auth/refresh', '/auth/me']);
    expect((await savedUserSession())?.tokens.accessToken, 'access-1');
  });

  test('signs out when the refresh token is rejected', () async {
    await createSessionStorage().save(
      userSession(accessToken: 'expired', refreshToken: 'expired'),
    );
    await restore();
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.failure?.type, ApiErrorType.unauthorized);
    expect(await savedUserSession(), isNull);
  });

  test('stays signed in offline', () async {
    await createSessionStorage().save(userSession());
    api.isOffline = true;
    await restore();
    expect(auth.status, AuthStatus.signedIn);
    expect(auth.user?.displayName, 'Test User');
  });

  test('logging out removes everything that was saved', () async {
    await restore();
    await signIn();
    await auth.logOut();
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.user, isNull);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(await SharedPreferencesAsync().getAll(), isEmpty);
  });

  test('a late profile response does not undo a logout', () async {
    await createSessionStorage().save(userSession());
    final gate = Completer<void>();
    api.gate = gate.future;
    await restore();
    await auth.logOut();
    gate.complete();
    await pumpEventQueue();
    expect(auth.status, AuthStatus.signedOut);
    expect(await savedUserSession(), isNull);
  });

  test('ignores tokens left over from an earlier installation', () async {
    await createSessionStorage().save(userSession());
    // iOS clears preferences on uninstall, but not the Keychain.
    await SharedPreferencesAsync().clear();
    await restore();
    expect(auth.status, AuthStatus.signedOut);
  });
}
