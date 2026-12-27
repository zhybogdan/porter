import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/health/health_screen.dart';
import 'not_found_screen.dart';

/// Every address in the app and the screen behind it.
abstract final class Routes {
  static const home = '/';
}

/// One router for the life of the app: it remembers where the user is, so a
/// second one would send them back to the start.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HealthScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});
