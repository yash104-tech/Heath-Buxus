import 'dart:math';

import '../../domain/auth_models.dart';
import '../../domain/auth_repository.dart';

/// [DEMO DATA] In-memory stand-in for the real Health Buxus Cloud Platform
/// auth flow described in the HLD. The OTP is always logged to the console
/// (never shown to a real user) so the sign-in screen is testable without
/// a backend. Replace with a Dio-backed implementation once the API exists.
class MockAuthRepository implements AuthRepository {
  final _random = Random();
  String? _lastPhoneOtp;
  String? _lastEmailOtp;
  bool _signedIn = false;

  String _sixDigitOtp() => (_random.nextInt(900000) + 100000).toString();

  @override
  Future<AuthenticationChallenge> requestOtp({
    required String phoneNo,
    String? email,
    required AuthenticationType type,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _lastPhoneOtp = _sixDigitOtp();
    _lastEmailOtp = type == AuthenticationType.twoFactor
        ? _sixDigitOtp()
        : null;

    // ignore: avoid_print
    print(
      '[DEMO] Phone OTP: $_lastPhoneOtp'
      '${_lastEmailOtp != null ? ', Email OTP: $_lastEmailOtp' : ''}',
    );

    return AuthenticationChallenge(
      token: 'demo-auth-token-${_random.nextInt(1 << 31)}',
      phoneNo: phoneNo,
      email: email,
      type: type,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      previewPhoneOtp: _lastPhoneOtp,
      previewEmailOtp: _lastEmailOtp,
    );
  }

  @override
  Future<AuthorizationGrant> verifyOtp({
    required AuthenticationChallenge challenge,
    required String phoneOtp,
    String? emailOtp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (challenge.isExpired) {
      throw StateError('OTP challenge expired. Please request a new code.');
    }
    if (phoneOtp != _lastPhoneOtp) {
      throw StateError('Incorrect phone OTP.');
    }
    if (challenge.type == AuthenticationType.twoFactor &&
        emailOtp != _lastEmailOtp) {
      throw StateError('Incorrect email OTP.');
    }

    return AuthorizationGrant(
      authorizationToken: 'demo-authz-${_random.nextInt(1 << 31)}',
      clientId: 'demo-client-${_random.nextInt(1 << 31)}',
    );
  }

  @override
  Future<AuthTokenPair> exchangeForTokens(AuthorizationGrant grant) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _signedIn = true;
    return AuthTokenPair(
      accessToken: 'demo-access-${_random.nextInt(1 << 31)}',
      refreshToken: 'demo-refresh-${_random.nextInt(1 << 31)}',
      accessTokenExpiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<AuthTokenPair> refreshTokens(String refreshToken) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return AuthTokenPair(
      accessToken: 'demo-access-${_random.nextInt(1 << 31)}',
      refreshToken: 'demo-refresh-${_random.nextInt(1 << 31)}',
      accessTokenExpiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }

  @override
  Future<AuthState> restoreSession() async {
    if (!_signedIn) return AuthState.signedOut;
    return const AuthState(
      isSignedIn: true,
      userId: 'demo-user-1',
      clientId: 'demo-client-1',
    );
  }
}
