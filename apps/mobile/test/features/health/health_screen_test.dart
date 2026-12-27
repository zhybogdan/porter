import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:porter/api/api_client.dart';
import 'package:porter/main.dart';

/// Stands in for the network, so the generated client itself is under test.
class _FakeNetwork implements HttpClientAdapter {
  _FakeNetwork(this.answer);

  ResponseBody Function(RequestOptions options) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => answer(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _report(int statusCode, String status, String database) =>
    ResponseBody.fromString(
      '{"status":"$status","database":"$database","uptimeSeconds":1}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

ResponseBody _refuse(RequestOptions options) =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'refused',
    );

void main() {
  Future<_FakeNetwork> open(
    WidgetTester tester,
    ResponseBody Function(RequestOptions options) answer,
  ) async {
    final network = _FakeNetwork(answer);
    final api = createApiClient(apiUrl: 'http://api.test');
    api.dio.httpClientAdapter = network;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(api)],
        child: const MainApp(),
      ),
    );
    await tester.pumpAndSettle();
    return network;
  }

  testWidgets('says the API is up', (tester) async {
    late Uri asked;
    await open(tester, (options) {
      asked = options.uri;
      return _report(200, 'ok', 'up');
    });

    expect(find.text('The API is up'), findsOneWidget);
    expect(asked, Uri.parse('http://api.test/health'));
  });

  testWidgets('tells a dead database from a dead API', (tester) async {
    await open(tester, (_) => _report(503, 'degraded', 'down'));

    expect(find.text('The API is up, its database is down'), findsOneWidget);
  });

  testWidgets('recovers after "Check again"', (tester) async {
    final network = await open(tester, _refuse);
    expect(find.text('Cannot reach the API'), findsOneWidget);

    network.answer = (_) => _report(200, 'ok', 'up');
    await tester.tap(find.text('Check again'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('The API is up'), findsOneWidget);
  });
}
