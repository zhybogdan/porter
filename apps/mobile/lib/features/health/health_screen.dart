import 'package:material_ui/material_ui.dart';

import 'health_repository.dart';

/// Shows whether the app reaches the API. A placeholder until sign-in exists.
class HealthScreen extends StatefulWidget {
  const HealthScreen({required this.repository, super.key});

  final HealthRepository repository;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  late Future<Health> _health = widget.repository.check();

  void _checkAgain() {
    setState(() {
      _health = widget.repository.check();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Porter')),
      body: Center(
        child: FutureBuilder<Health>(
          future: _health,
          builder: (context, snapshot) {
            final health = snapshot.data;
            if (snapshot.connectionState != ConnectionState.done ||
                health == null) {
              return const CircularProgressIndicator(
                semanticsLabel: 'Checking the API',
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Text(switch (health) {
                  Health.ok => 'The API is up',
                  Health.databaseDown => 'The API is up, its database is down',
                  Health.unreachable => 'Cannot reach the API',
                }),
                FilledButton(
                  onPressed: _checkAgain,
                  child: const Text('Check again'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
