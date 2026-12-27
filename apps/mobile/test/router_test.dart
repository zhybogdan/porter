import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:porter/main.dart';
import 'package:porter/router.dart';

import 'fake_api.dart';

void main() {
  Future<ProviderContainer> open(WidgetTester tester, FakeApi api) async {
    final container = api.container();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> signIn(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextFormField).first, 'a@porter.test');
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('sign in, then sign out', (tester) async {
    await open(tester, FakeApi());
    expect(find.text('Sign in to Porter'), findsOneWidget);

    await signIn(tester, 'right');
    expect(find.text('Signed in as Demo Person'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to Porter'), findsOneWidget);
    expect(find.textContaining('session has ended'), findsNothing);
  });

  testWidgets('a wrong password can be corrected', (tester) async {
    await open(tester, FakeApi());

    await signIn(tester, 'wrong');
    expect(find.text('Wrong email or password.'), findsOneWidget);

    await signIn(tester, 'right');
    expect(find.text('Signed in as Demo Person'), findsOneWidget);
  });

  testWidgets('empty fields are named and nothing is sent', (tester) async {
    final api = FakeApi();
    await open(tester, api);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(api.calls, isEmpty);
  });

  testWidgets('signing in offline says so', (tester) async {
    await open(tester, FakeApi()..online = false);

    await signIn(tester, 'right');

    expect(find.textContaining('could not be reached'), findsOneWidget);
    expect(find.text('Sign in to Porter'), findsOneWidget);
  });

  testWidgets('a failed profile after sign-in can be retried', (tester) async {
    final api = FakeApi()..meStatus = 500;
    await open(tester, api);
    await signIn(tester, 'right');
    expect(find.text('Try again'), findsOneWidget);

    api.meStatus = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as Demo Person'), findsOneWidget);
  });

  testWidgets('a manager only gets the way to the console', (tester) async {
    final container = await open(
      tester,
      FakeApi(role: 'manager', storedToken: 'refresh-0'),
    );
    expect(find.text('Your console is on the web'), findsOneWidget);

    container.read(routerProvider).go(Routes.home);
    await tester.pumpAndSettle();
    expect(find.text('Your console is on the web'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to Porter'), findsOneWidget);
  });

  testWidgets('starting offline keeps the session', (tester) async {
    final api = FakeApi(storedToken: 'refresh-0')..online = false;
    await open(tester, api);
    expect(find.text('Try again'), findsOneWidget);

    api.online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as Demo Person'), findsOneWidget);
  });

  testWidgets('a session revoked elsewhere leads to sign-in', (tester) async {
    final api = FakeApi(storedToken: 'refresh-0')..revokeSession();
    await open(tester, api);

    expect(find.text('Sign in to Porter'), findsOneWidget);
    expect(find.textContaining('session has ended'), findsOneWidget);
  });

  testWidgets('an unknown address has a way back', (tester) async {
    final container = await open(tester, FakeApi(storedToken: 'refresh-0'));
    container.read(routerProvider).go('/no-such-page');
    await tester.pumpAndSettle();
    expect(find.text('There is no such page'), findsOneWidget);

    await tester.tap(find.text('Go to the start'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as Demo Person'), findsOneWidget);
  });

  testWidgets('no address is open without signing in', (tester) async {
    final container = await open(tester, FakeApi());

    for (final path in [Routes.home, Routes.manager, '/no-such-page']) {
      container.read(routerProvider).go(path);
      await tester.pumpAndSettle();
      expect(find.text('Sign in to Porter'), findsOneWidget, reason: path);
    }
  });
}
