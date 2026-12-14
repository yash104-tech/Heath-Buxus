import 'package:local_auth/local_auth.dart';

/// Thin wrapper over [LocalAuthentication]. Used to gate app resume with
/// Face ID / Touch ID / Android biometric prompt once a user has signed
/// in via OTP — biometrics authenticate the *device session*, they are
/// never a substitute for the OTP identity check itself.
class BiometricService {
  BiometricService([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<bool> get isAvailable async {
    try {
      return await _auth.canCheckBiometrics && await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({String reason = 'Unlock Health Buxus'}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
