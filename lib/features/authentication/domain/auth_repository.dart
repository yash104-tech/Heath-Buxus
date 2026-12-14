import 'auth_models.dart';

/// Abstract boundary between UI/state and whatever actually performs
/// authentication. A real implementation calls the Health Buxus Cloud
/// Platform API (see HLD §2); until that backend exists, screens are
/// wired against [MockAuthRepository] only — never against invented
/// "real" network calls.
abstract interface class AuthRepository {
  /// Step 1: request OTP(s) for the given phone (+ email if TFA).
  Future<AuthenticationChallenge> requestOtp({
    required String phoneNo,
    String? email,
    required AuthenticationType type,
  });

  /// Step 2: verify the OTP(s) the user received against the challenge.
  Future<AuthorizationGrant> verifyOtp({
    required AuthenticationChallenge challenge,
    required String phoneOtp,
    String? emailOtp,
  });

  /// Step 3: exchange the authorization grant for an access/refresh pair.
  Future<AuthTokenPair> exchangeForTokens(AuthorizationGrant grant);

  /// Step 4 (later calls): refresh an expired access token.
  Future<AuthTokenPair> refreshTokens(String refreshToken);

  Future<void> signOut();

  /// Current session, if any was persisted from a previous launch.
  Future<AuthState> restoreSession();
}
