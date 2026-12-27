import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'session/session.dart';

/// Covers the app while it finds out who is signed in.
class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ref.watch(sessionProvider).isLoading
            ? const CircularProgressIndicator(semanticsLabel: 'Starting Porter')
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    const Text(
                      'Porter could not be reached. Check your connection.',
                      textAlign: TextAlign.center,
                    ),
                    FilledButton(
                      onPressed: () => ref.invalidate(sessionProvider),
                      child: const Text('Try again'),
                    ),
                    TextButton(
                      onPressed: ref.read(sessionProvider.notifier).signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
