import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porter_api/porter_api.dart';

import '../api/api_client.dart';
import 'session_tokens.dart';

/// The client for everything behind the sign-in. Repositories take it from
/// here and never deal with tokens.
final apiClientProvider = Provider<PorterApi>((ref) {
  // A copy with the same address and connections, so that the refresh call
  // itself never passes through the interceptor that is waiting for it.
  final dio = ref.watch(publicApiProvider).dio.clone();
  dio.interceptors.add(
    SessionInterceptor(ref.watch(sessionTokensProvider), dio),
  );
  return PorterApi(dio: dio);
});

/// Signs every request with the access token. When the API answers 401, gets
/// a new token and repeats the request once, so an expired token is never
/// noticed by a screen.
class SessionInterceptor extends Interceptor {
  SessionInterceptor(this._tokens, this._dio);

  static const _session = 'session';
  static const _token = 'token';
  static const _repeated = 'repeated';

  final SessionTokens _tokens;
  final Dio _dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final session = _tokens.session;
      final token = await _tokens.accessToken();
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_session] = session;
      options.extra[_token] = token;
      handler.next(options);
    } catch (error) {
      handler.reject(_failure(options, error));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[_repeated] == true ||
        // Someone else may have signed in meanwhile. Their token must not
        // carry the previous user's request.
        !identical(options.extra[_session], _tokens.session)) {
      return handler.next(err);
    }

    try {
      await _tokens.replace(options.extra[_token] as String?);
      options.extra[_repeated] = true;
      handler.resolve(await _dio.fetch<Object?>(options));
    } catch (error) {
      handler.next(_failure(options, error));
    }
  }

  DioException _failure(RequestOptions options, Object error) =>
      error is DioException
      ? error
      : DioException(requestOptions: options, error: error);
}
