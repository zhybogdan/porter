import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:porter_api/porter_api.dart';

import 'features/home/home_screen.dart';
import 'features/home/manager_screen.dart';
import 'features/sign_in/sign_in_screen.dart';
import 'not_found_screen.dart';
import 'session/session.dart';

/// Every address in the app and the screen behind it.
abstract final class Routes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const manager = '/manager';
}

/// One router for the life of the app: it remembers where the user is, so a
/// second one would send them back to the start.
final routerProvider = Provider<GoRouter>((ref) {
  // Tells the router to ask `_redirect` again when the session changes.
  final sessionChanged = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => sessionChanged.value++);

  final router = GoRouter(
    refreshListenable: sessionChanged,
    redirect: (context, state) =>
        _redirect(ref.read(sessionProvider).value, state.uri.path),
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.manager,
        builder: (context, state) => const ManagerScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  ref.onDispose(sessionChanged.dispose);
  return router;
});

/// Where to send the user instead of [path], or null to let them through.
///
/// This decides what is shown, not what is allowed: the API checks the rights
/// on every request.
String? _redirect(Session? session, String path) {
  final allowed = switch (session) {
    // Still finding out who this is; the start screen covers the app.
    null => null,
    SignedOut() => Routes.signIn,
    SignedIn(profile: Profile(role: UserRole.manager)) => Routes.manager,
    SignedIn() =>
      path == Routes.signIn || path == Routes.manager ? Routes.home : null,
  };
  return allowed == path ? null : allowed;
}
