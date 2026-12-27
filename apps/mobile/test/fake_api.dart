import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:porter/api/api_client.dart';

/// Stands in for the network and keeps the API's rules about tokens: a refresh
/// token works once, and showing it again ends the session. The generated
/// client itself is under test.
class FakeApi implements HttpClientAdapter {
  /// [storedToken] is what the phone remembers from the last launch.
  FakeApi({this.role = 'resident', String? storedToken}) {
    FlutterSecureStorage.setMockInitialValues({'refresh_token': ?storedToken});
    _refreshToken = storedToken;
  }

  String role;
  var online = true;

  /// Status for `GET /me` in place of the usual answer.
  int? meStatus;

  /// Holds the answer to a refresh until completed.
  Completer<void>? refreshGate;

  final calls = <String>[];
  String? _accessToken;
  String? _refreshToken;
  var _issued = 0;

  int count(String call) => calls.where((c) => c == call).length;
  bool get sessionAlive => _refreshToken != null;

  void expireAccessToken() => _accessToken = null;
  void revokeSession() => _accessToken = _refreshToken = null;

  ProviderContainer container() {
    final api = createApiClient(apiUrl: 'http://api.test');
    api.dio.httpClientAdapter = this;
    return ProviderContainer.test(
      overrides: [publicApiProvider.overrideWithValue(api)],
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final call = '${options.method} ${options.path}';
    calls.add(call);
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final body = options.data is String
        ? jsonDecode(options.data as String) as Map<String, dynamic>
        : const <String, dynamic>{};

    switch (call) {
      case 'POST /auth/login':
        return body['password'] == 'right' ? _issue() : _json(401, {});
      case 'POST /auth/refresh':
        final accepted = body['refreshToken'] == _refreshToken;
        // The old token is retired before the answer leaves, as in the API.
        if (!accepted) revokeSession();
        final answer = accepted ? _issue() : _json(401, {});
        await refreshGate?.future;
        return answer;
      case 'POST /auth/logout':
        if (body['refreshToken'] == _refreshToken) revokeSession();
        return ResponseBody.fromString('', 204);
      case 'GET /me':
        final signed =
            _accessToken != null &&
            options.headers['Authorization'] == 'Bearer $_accessToken';
        if (meStatus case final status?) return _json(status, {});
        return signed
            ? _json(200, {
                'id': 'u1',
                'email': 'demo@porter.test',
                'fullName': 'Demo Person',
                'orgId': 'o1',
                'role': role,
              })
            : _json(401, {});
    }
    return _json(404, {});
  }

  ResponseBody _issue() {
    _issued++;
    _accessToken = 'access-$_issued';
    _refreshToken = 'refresh-$_issued';
    return _json(200, {
      'accessToken': _accessToken,
      'expiresIn': 900,
      'refreshToken': _refreshToken,
    });
  }

  ResponseBody _json(int status, Map<String, Object?> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
