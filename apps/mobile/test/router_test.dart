import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porter/features/health/health_repository.dart';
import 'package:porter/main.dart';
import 'package:porter/router.dart';

void main() {
  testWidgets('an unknown address has a way back', (tester) async {
    final container = ProviderContainer.test(
      overrides: [healthProvider.overrideWith((ref) => Health.ok)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MainApp()),
    );
    container.read(routerProvider).go('/no-such-page');
    await tester.pumpAndSettle();
    expect(find.text('There is no such page'), findsOneWidget);

    await tester.tap(find.text('Go to the start'));
    await tester.pumpAndSettle();

    expect(find.text('The API is up'), findsOneWidget);
  });
}
