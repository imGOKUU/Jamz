import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_user.dart';
import 'auth_providers.dart';

/// The signed-in user for the whole app (null = signed out).
/// Restored from local storage on startup; the router listens to it.
final authSessionProvider =
    AsyncNotifierProvider<AuthSessionNotifier, AppUser?>(
  AuthSessionNotifier.new,
);

class AuthSessionNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final result = await ref.read(getCurrentUserUseCaseProvider)();
    return result.valueOrNull;
  }

  /// Called by view models after a successful login / register.
  void setUser(AppUser user) => state = AsyncData(user);

  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider)();
    state = const AsyncData(null);
  }

  /// A private request returned 401: the token is no longer valid.
  Future<void> onUnauthorized() async {
    if (state.value != null) await logout();
  }
}
