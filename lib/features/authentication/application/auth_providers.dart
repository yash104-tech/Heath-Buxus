import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_auth_repository.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

/// Swap this single provider for a real Dio-backed repository once the
/// Health Buxus Cloud Platform API exists — nothing else in the app
/// should need to change.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

/// Current session state, restored on app start.
final authStateProvider = FutureProvider<AuthState>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.restoreSession();
});

/// Drives the sign-in screen's multi-step OTP flow.
class SignInController extends AsyncNotifier<AuthenticationChallenge?> {
  @override
  Future<AuthenticationChallenge?> build() async => null;

  Future<void> requestOtp({
    required String phoneNo,
    String? email,
    required AuthenticationType type,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repo.requestOtp(phoneNo: phoneNo, email: email, type: type),
    );
  }

  /// Discards the current challenge so the user can re-enter their number.
  void reset() {
    state = const AsyncData(null);
  }

  Future<bool> verifyAndSignIn({
    required String phoneOtp,
    String? emailOtp,
  }) async {
    final challenge = state.valueOrNull;
    if (challenge == null) return false;

    final repo = ref.read(authRepositoryProvider);
    try {
      final grant = await repo.verifyOtp(
        challenge: challenge,
        phoneOtp: phoneOtp,
        emailOtp: emailOtp,
      );
      await repo.exchangeForTokens(grant);
      ref.invalidate(authStateProvider);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final signInControllerProvider =
    AsyncNotifierProvider<SignInController, AuthenticationChallenge?>(
      SignInController.new,
    );

/// Signs the current user out and refreshes [authStateProvider].
/// Health Buxus is passwordless (OTP-based per the HLD), so there is no
/// "forgot password" flow — losing access to sign-in means re-verifying
/// via the same phone/email OTP flow as sign-in.
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(authRepositoryProvider).signOut();
    ref.invalidate(authStateProvider);
  };
});
