import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../session/session.dart';
import 'sign_out_button.dart';

/// The start for residents and technicians. A placeholder until the list of
/// requests exists.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Porter'),
        actions: const [SignOutButton()],
      ),
      body: Center(
        child: switch (session) {
          SignedIn(:final profile) => Text('Signed in as ${profile.fullName}'),
          _ => null,
        },
      ),
    );
  }
}
