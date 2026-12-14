/// Matches the two authentication modes from the Health Buxus HLD §2.1.
/// TFA (phone + email, both OTP'd) is the default; SFA (phone only) is
/// the user-selectable lighter option.
enum AuthenticationType { singleFactor, twoFactor }

/// Returned after requesting OTPs. Mirrors the HLD's `AuthenticationToken`:
/// short-lived, only provable to pair the OTP verification with the
/// original request. Never itself grants data access.
class AuthenticationChallenge {
  const AuthenticationChallenge({
    required this.token,
    required this.phoneNo,
    required this.email,
    required this.type,
    required this.expiresAt,
    this.previewPhoneOtp,
    this.previewEmailOtp,
  });

  final String token;
  final String phoneNo;
  final String? email;
  final AuthenticationType type;
  final DateTime expiresAt;

  /// [DEMO DATA] The OTP(s) just generated, surfaced only because there is
  /// no real SMS/email backend yet — shown on-screen with an "Auto-fill"
  /// affordance instead of requiring a real device log. Never populate
  /// these once a real OTP delivery provider is wired in.
  final String? previewPhoneOtp;
  final String? previewEmailOtp;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Returned after successful OTP verification. Mirrors the HLD's
/// `AuthorizationToken` + `ClientID`: identifies the device/session but
/// still cannot fetch user data directly — it must be exchanged for an
/// Access/Refresh Token pair.
class AuthorizationGrant {
  const AuthorizationGrant({
    required this.authorizationToken,
    required this.clientId,
  });

  final String authorizationToken;
  final String clientId;
}

/// The pair actually used to call authenticated APIs. Access Token is
/// short-lived (~15 min per the HLD); Refresh Token renews it without
/// re-prompting for OTP.
class AuthTokenPair {
  const AuthTokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime accessTokenExpiresAt;

  bool get isAccessTokenExpired => DateTime.now().isAfter(accessTokenExpiresAt);
}

/// What the rest of the app actually cares about.
class AuthState {
  const AuthState({required this.isSignedIn, this.userId, this.clientId});

  final bool isSignedIn;
  final String? userId;
  final String? clientId;

  static const signedOut = AuthState(isSignedIn: false);
}
