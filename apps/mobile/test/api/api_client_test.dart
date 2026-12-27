import 'package:flutter_test/flutter_test.dart';
import 'package:porter/api/api_client.dart';

void main() {
  test('points the client at the given address', () {
    final api = createApiClient(apiUrl: 'http://10.0.2.2:3000');

    expect(api.dio.options.baseUrl, 'http://10.0.2.2:3000');
  });

  for (final apiUrl in ['', '10.0.2.2:3000', 'localhost:3000', '/api']) {
    test('refuses "$apiUrl" and names the variable', () {
      expect(
        () => createApiClient(apiUrl: apiUrl),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'API_URL')),
      );
    });
  }
}
