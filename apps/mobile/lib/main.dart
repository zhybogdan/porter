import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'router.dart';
import 'session/session.dart';
import 'start_screen.dart';
import 'theme/porter_theme.dart';

void main() {
  final container = ProviderContainer();
  // Providers are built on first use. This one is built now, so a missing
  // API_URL stops the app at launch and not on some screen later.
  container.read(publicApiProvider);

  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // An error keeps the previous value next to it, so both are asked about.
    final known = ref.watch(
      sessionProvider.select((s) => s.hasValue && !s.hasError),
    );

    return MaterialApp.router(
      title: 'Porter',
      theme: porterTheme,
      routerConfig: ref.watch(routerProvider),
      // Until it is known who is signed in, the start screen stands in for
      // every address. The address itself stays, and opens afterwards.
      builder: (context, screen) => known ? screen! : const StartScreen(),
    );
  }
}
