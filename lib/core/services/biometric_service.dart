import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

enum BiometricOutcome {
  authenticated,
  cancelled,
  notConfigured,
  lockedOut,
  error,
}

class BiometricService {
  final LocalAuthentication _auth;

  BiometricService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  Future<BiometricOutcome> authenticateOwner() async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!isSupported && !canCheck) {
        return BiometricOutcome.notConfigured;
      }

      final didAuth = await _auth.authenticate(
        localizedReason: 'Verify device owner identity to export feedback CSV',
        options: const AuthenticationOptions(
          biometricOnly: false, // Allows PIN / Pattern / Password fallback
          stickyAuth: true,
        ),
      );

      return didAuth
          ? BiometricOutcome.authenticated
          : BiometricOutcome.cancelled;
    } on PlatformException catch (e) {
      if (e.code == auth_error.notEnrolled ||
          e.code == auth_error.passcodeNotSet ||
          e.code == auth_error.notAvailable) {
        return BiometricOutcome.notConfigured;
      }
      if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        return BiometricOutcome.lockedOut;
      }
      return BiometricOutcome.error;
    }
  }
}
