import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:porter_api/porter_api.dart';

import '../api/api_client.dart';

final sessionTokensProvider = Provider<SessionTokens>(
  (ref) => SessionTokens(ref.watch(publicApiProvider).getAuthApi()),
);

/// The API no longer accepts this session: sign in again.
class SessionEnded implements Exception {
  const SessionEnded();
}

/// Holds the two tokens and renews them.
///
/// The access token lives in memory only: it works for fifteen minutes and is
/// cheap to replace. The refresh token has to survive a restart, so it goes to
/// the system's encrypted storage.
class SessionTokens {
  SessionTokens(this._api);

  static const _key = 'refresh_token';

  /// In the browser every tab keeps a session of its own. Two tabs sharing one
  /// refresh token would present it twice, and the API answers that by ending
  /// the session.
  static const _storage = FlutterSecureStorage(
    webOptions: WebOptions(useSessionStorage: true),
  );

  final AuthApi _api;

  /// Called when the API refuses the refresh token.
  void Function()? onEnded;

  String? _accessToken;
  Future<String>? _renewal;

  /// Replaced on every sign-in and sign-out, so an answer that belongs to the
  /// previous session can be told apart.
  Object get session => _session;
  Object _session = Object();

  Future<bool> get exist async => await _storage.read(key: _key) != null;

  Future<void> signIn(String email, String password) async {
    final response = await _api.authControllerLogin(
      loginDto: LoginDto(email: email, password: password),
    );
    _startOver();
    await _keep(response.data!);
  }

  /// Forgets the tokens at once and tells the API in the background, so
  /// signing out works without a connection too.
  Future<void> signOut() async {
    _startOver();
    final refreshToken = await _storage.read(key: _key);
    await _storage.delete(key: _key);
    if (refreshToken != null) unawaited(_revoke(refreshToken));
  }

  /// A token to send with a request.
  Future<String> accessToken() async => _accessToken ?? await _renewOnce();

  /// A replacement for [refused], a token the API answered with 401.
  Future<String> replace(String? refused) {
    // Another request may have renewed it while this one was on its way.
    if (_accessToken == refused) _accessToken = null;
    return accessToken();
  }

  /// One renewal for the whole app: whoever comes while it runs waits for it.
  /// A second one would present the same refresh token again, which the API
  /// takes for theft.
  Future<String> _renewOnce() {
    final running = _renewal;
    if (running != null) return running;

    late final Future<String> renewal;
    renewal = _renew().whenComplete(() {
      if (identical(_renewal, renewal)) _renewal = null;
    });
    return _renewal = renewal;
  }

  Future<String> _renew() async {
    final session = _session;
    final refreshToken = await _storage.read(key: _key);
    if (refreshToken == null) throw const SessionEnded();

    final TokenPair pair;
    try {
      final response = await _api.authControllerRefresh(
        refreshTokenDto: RefreshTokenDto(refreshToken: refreshToken),
      );
      pair = response.data!;
    } on DioException catch (error) {
      // Only a refusal ends the session. No connection or a broken server says
      // nothing about the token, so it is kept for the next try.
      if (error.response?.statusCode != 401) rethrow;
      if (identical(session, _session)) {
        _startOver();
        await _storage.delete(key: _key);
        onEnded?.call();
      }
      throw const SessionEnded();
    }

    // Signed out while the answer was on its way: the new token must not
    // bring the session back.
    if (!identical(session, _session)) {
      unawaited(_revoke(pair.refreshToken));
      throw const SessionEnded();
    }
    await _keep(pair);
    return pair.accessToken;
  }

  Future<void> _keep(TokenPair pair) {
    _accessToken = pair.accessToken;
    return _storage.write(key: _key, value: pair.refreshToken);
  }

  void _startOver() {
    _session = Object();
    _accessToken = null;
    _renewal = null;
  }

  Future<void> _revoke(String refreshToken) async {
    try {
      await _api.authControllerLogout(
        refreshTokenDto: RefreshTokenDto(refreshToken: refreshToken),
      );
    } on DioException {
      // The phone has already forgotten the token. Unrevoked, it expires on
      // its own.
    }
  }
}
