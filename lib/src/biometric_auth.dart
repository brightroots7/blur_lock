import 'package:local_auth/local_auth.dart';

class BiometricAuth {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Checks if device supports biometrics and is enrolled.
  static Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      final enrolled = await _auth.getAvailableBiometrics();
      print("Available biometrics: $enrolled");
      return (canCheck || isSupported) && enrolled.isNotEmpty;
    } catch (e) {
      print("Biometric check error: $e");
      return false;
    }
  }

  /// Prompts the system biometric sheet.
  static Future<bool> authenticate({
    String reason = 'Authenticate to unlock',
    bool stickyAuth = false,
    bool useErrorDialogs = true,
    bool biometricOnly = false, // <-- changed (allows PIN/Pattern fallback)
  }) async {
    try {
      final success = await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: biometricOnly,
          stickyAuth: stickyAuth,
          useErrorDialogs: useErrorDialogs,
          sensitiveTransaction: true,
        ),
      );
      return success;
    } catch (e) {
      print("Authentication error: $e");
      return false;
    }
  }
}
