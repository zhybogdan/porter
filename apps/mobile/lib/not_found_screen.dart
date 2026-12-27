import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';

/// Shown for an address no route matches: a mistyped URL in the browser or a
/// link from an older version of the app.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Porter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('There is no such page'),
            FilledButton(
              onPressed: () => context.go(Routes.home),
              child: const Text('Go to the start'),
            ),
          ],
        ),
      ),
    );
  }
}
