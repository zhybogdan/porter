import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porter_api/porter_api.dart';

/// Where the API listens, passed at build time:
/// `--dart-define=API_URL=http://10.0.2.2:3000`.
///
/// There is no default. The right address differs between the emulator, the
/// browser and production, so a default would be wrong somewhere, and the
/// mistake would look like a network failure.
const _apiUrl = String.fromEnvironment('API_URL');

/// The client for calls that need no sign-in: login, refresh and logout.
/// Everything else goes through `apiClientProvider`.
final publicApiProvider = Provider<PorterApi>((ref) => createApiClient());

/// Builds the generated client, pointed at [apiUrl].
PorterApi createApiClient({String apiUrl = _apiUrl}) {
  final uri = Uri.tryParse(apiUrl);
  if (uri == null || !uri.isScheme('http') && !uri.isScheme('https')) {
    throw ArgumentError.value(
      apiUrl,
      'API_URL',
      'Pass the API address with --dart-define=API_URL=http://...',
    );
  }

  final api = PorterApi(basePathOverride: apiUrl);
  // The generator allows three seconds for an answer. On a phone that is too
  // little, and a refresh whose answer is lost costs the user their session:
  // the API has already retired the old token.
  api.dio.options
    ..connectTimeout = const Duration(seconds: 10)
    ..receiveTimeout = const Duration(seconds: 20);
  return api;
}
