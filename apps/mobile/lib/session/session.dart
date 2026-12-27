import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porter_api/porter_api.dart';

import 'session_interceptor.dart';
import 'session_tokens.dart';

/// Who is using the app. The router reads it to decide which screens are open.
sealed class Session {
  const Session();
}

class SignedOut extends Session {
  const SignedOut({this.ended = false});

  /// The API ended the session, the user did not ask for it.
  final bool ended;
}

class SignedIn extends Session {
  const SignedIn(this.profile);

  final Profile profile;
}

/// Loading and error exist only while the app finds out who is signed in.
final sessionProvider = AsyncNotifierProvider<SessionController, Session>(
  SessionController.new,
  // Riverpod would repeat a failed start by itself. The start screen has a
  // button for that, and it should not change under the user's finger.
  retry: (_, _) => null,
);

enum SignInFailure { wrongCredentials, unreachable, server }

class SessionController extends AsyncNotifier<Session> {
  SessionTokens get _tokens => ref.read(sessionTokensProvider);

  @override
  Future<Session> build() {
    _tokens.onEnded = () {
      if (state.value is SignedIn) {
        state = const AsyncData(SignedOut(ended: true));
      }
    };
    return _load();
  }

  Future<Session> _load() async {
    if (!await _tokens.exist) return const SignedOut();
    try {
      final response = await ref
          .read(apiClientProvider)
          .getMeApi()
          .meControllerProfile();
      return SignedIn(response.data!);
    } on DioException catch (error) {
      if (error.error is SessionEnded) return const SignedOut(ended: true);
      rethrow;
    }
  }

  /// Returns why it failed, or null when the user is in.
  Future<SignInFailure?> signIn(String email, String password) async {
    try {
      await _tokens.signIn(email, password);
    } on DioException catch (error) {
      return switch (error.response?.statusCode) {
        // 422 is an address the API does not take for an email. No account
        // has one, so the answer to the user is the same.
        401 || 422 => SignInFailure.wrongCredentials,
        null => SignInFailure.unreachable,
        _ => SignInFailure.server,
      };
    }
    state = await AsyncValue.guard(_load);
    return null;
  }

  Future<void> signOut() async {
    await _tokens.signOut();
    state = const AsyncData(SignedOut());
  }
}
