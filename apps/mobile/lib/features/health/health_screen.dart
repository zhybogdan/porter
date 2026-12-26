import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'health_repository.dart';

/// Shows whether the app reaches the API. A placeholder until sign-in exists.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Porter')),
      body: Center(
        // A repeated check keeps the previous answer while it loads, so
        // loading is asked about first.
        child: health.isLoading
            ? const CircularProgressIndicator(
                semanticsLabel: 'Checking the API',
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  Text(switch (health.value) {
                    Health.ok => 'The API is up',
                    Health.databaseDown =>
                      'The API is up, its database is down',
                    Health.unreachable => 'Cannot reach the API',
                    null => 'The check itself failed',
                  }),
                  FilledButton(
                    onPressed: () => ref.invalidate(healthProvider),
                    child: const Text('Check again'),
                  ),
                ],
              ),
      ),
    );
  }
}
