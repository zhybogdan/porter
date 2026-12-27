import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'router.dart';
import 'theme/porter_theme.dart';

void main() {
  final container = ProviderContainer();
  // Providers are built on first use. This one is built now, so a missing
  // API_URL stops the app at launch and not on some screen later.
  container.read(apiClientProvider);

  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Porter',
      theme: porterTheme,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
