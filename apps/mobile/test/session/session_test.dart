import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porter/session/session.dart';
import 'package:porter/session/session_interceptor.dart';

import '../fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<String?> stored() =>
      const FlutterSecureStorage().read(key: 'refresh_token');

  Future<(FakeApi, ProviderContainer)> signedIn() async {
    final api = FakeApi(storedToken: 'refresh-0');
    final container = api.container();
    expect(await container.read(sessionProvider.future), isA<SignedIn>());
    api.calls.clear();
    return (api, container);
  }

  Future<Object?> me(ProviderContainer container) =>
      container.read(apiClientProvider).getMeApi().meControllerProfile();

  test('a restart signs in with the stored token', () async {
    final api = FakeApi(storedToken: 'refresh-0');

    final session = await api.container().read(sessionProvider.future);

    expect((session as SignedIn).profile.fullName, 'Demo Person');
    expect(api.calls, ['POST /auth/refresh', 'GET /me']);
    expect(await stored(), 'refresh-1');
  });

  test('an expired access token is renewed unnoticed', () async {
    final (api, container) = await signedIn();
    api.expireAccessToken();

    await me(container);

    expect(api.calls, ['GET /me', 'POST /auth/refresh', 'GET /me']);
    expect(await stored(), 'refresh-2');
  });

  test('requests that expire together share one refresh', () async {
    final (api, container) = await signedIn();
    api.expireAccessToken();

    await Future.wait([for (var i = 0; i < 5; i++) me(container)]);

    expect(api.count('POST /auth/refresh'), 1);
    expect(api.sessionAlive, isTrue);
    expect(container.read(sessionProvider).value, isA<SignedIn>());
  });

  test('a refused refresh ends the session', () async {
    final (api, container) = await signedIn();
    api.revokeSession();

    await expectLater(me(container), throwsA(isA<DioException>()));

    final session = container.read(sessionProvider).value;
    expect((session as SignedOut).ended, isTrue);
    expect(await stored(), isNull);
  });

  test('losing the connection does not end the session', () async {
    final (api, container) = await signedIn();
    api.expireAccessToken();
    api.online = false;
    await expectLater(me(container), throwsA(isA<DioException>()));
    expect(container.read(sessionProvider).value, isA<SignedIn>());

    api.online = true;
    await me(container);

    expect(api.sessionAlive, isTrue);
  });

  test(
    'a request refused with a fresh token is not repeated forever',
    () async {
      final (api, container) = await signedIn();
      api.meStatus = 401;

      await expectLater(me(container), throwsA(isA<DioException>()));

      expect(api.calls, ['GET /me', 'POST /auth/refresh', 'GET /me']);
    },
  );

  test('signing out revokes the session and forgets the token', () async {
    final (api, container) = await signedIn();

    await container.read(sessionProvider.notifier).signOut();
    await pumpEventQueue();

    expect(api.sessionAlive, isFalse);
    expect(await stored(), isNull);
    expect((container.read(sessionProvider).value as SignedOut).ended, isFalse);
  });

  test('signing out works offline', () async {
    final (api, container) = await signedIn();
    api.online = false;

    await container.read(sessionProvider.notifier).signOut();
    await pumpEventQueue();

    expect(await stored(), isNull);
    expect(container.read(sessionProvider).value, isA<SignedOut>());
  });

  test('a refresh that answers after sign-out does not undo it', () async {
    final (api, container) = await signedIn();
    api.expireAccessToken();
    api.refreshGate = Completer();
    final request = expectLater(me(container), throwsA(isA<DioException>()));
    while (api.count('POST /auth/refresh') == 0) {
      await pumpEventQueue();
    }

    await container.read(sessionProvider.notifier).signOut();
    api.refreshGate!.complete();
    await request;
    await pumpEventQueue();

    expect(await stored(), isNull);
    expect(api.sessionAlive, isFalse);
  });
}
