import 'package:material_ui/material_ui.dart';

import 'api/api_client.dart';
import 'features/health/health_repository.dart';
import 'features/health/health_screen.dart';

void main() {
  final api = createApiClient();

  runApp(MainApp(healthRepository: HealthRepository(api.getHealthApi())));
}

class MainApp extends StatelessWidget {
  const MainApp({required this.healthRepository, super.key});

  final HealthRepository healthRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Porter',
      home: HealthScreen(repository: healthRepository),
    );
  }
}
