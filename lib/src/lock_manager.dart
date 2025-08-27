import 'package:shared_preferences/shared_preferences.dart';

class LockManager {
  static const String _pinKey = "blur_lock_pin";

  /// Save a PIN locally
  static Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  /// Retrieve stored PIN
  static Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  /// Validate entered PIN
  static Future<bool> validatePin(String pin) async {
    final savedPin = await getPin();
    return savedPin != null && savedPin == pin;
  }
}
