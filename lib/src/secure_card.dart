import 'dart:ui';
import 'package:flutter/material.dart';
import 'pin_dialog.dart';
import 'biometric_auth.dart';

class SecureCard extends StatefulWidget {
  final Widget child;
  final double blurStrength;
  final bool enableBiometrics;

  const SecureCard({
    super.key,
    required this.child,
    this.blurStrength = 12.0,
    this.enableBiometrics = true,
  });

  @override
  State<SecureCard> createState() => _SecureCardState();
}

class _SecureCardState extends State<SecureCard> {
  bool _unlocked = false;
  bool _biometricsAvailable = false;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    if (!widget.enableBiometrics) return;

    final available = await BiometricAuth.isAvailable();
    if (!mounted) return;

    setState(() => _biometricsAvailable = available);
    print("Biometrics available: $_biometricsAvailable");
  }

  void _showPinDialog() {
    showDialog(
      context: context,
      builder: (context) => PinDialog(
        onResult: (success) {
          if (success) {
            setState(() => _unlocked = true);
          }
        },
      ),
    );
  }

  Future<void> _tryBiometricUnlock() async {
    if (_isAuthenticating) return;

    setState(() => _isAuthenticating = true);

    try {
      final available = await BiometricAuth.isAvailable();
      print("Biometric available: $available");

      if (!available) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Biometric authentication not available"),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final bool ok = await BiometricAuth.authenticate(
        reason: 'Unlock your secure card',
        biometricOnly: false,
      );

      print("Authentication result: $ok");

      if (!mounted) return;

      if (ok) {
        setState(() => _unlocked = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Authentication successful!"),
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Authentication failed"),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print("Biometric error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Authentication error: ${e.toString()}"),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  void _lock() => setState(() => _unlocked = false);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        height: 220,
        child: Stack(
          children: [
            // Main content card
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.child,
              ),
            ),

            // Blur overlay when locked
            if (!_unlocked)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: widget.blurStrength,
                      sigmaY: widget.blurStrength,
                    ),
                    child: Container(
                      color: const Color(0x33000000),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.lock, color: Colors.white, size: 50),
                            const SizedBox(height: 10),
                            _isAuthenticating
                                ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            )
                                : const SizedBox(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Icon-only controls
            Positioned(
              bottom: 12,
              right: 12,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // When locked: fingerprint (if available) + pin
                  if (!_unlocked && _biometricsAvailable && widget.enableBiometrics)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FloatingActionButton(
                        heroTag: 'biometric_btn',
                        mini: true,
                        backgroundColor: const Color(0xFF111111),
                        onPressed: _isAuthenticating ? null : _tryBiometricUnlock,
                        child: _isAuthenticating
                            ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Icon(Icons.fingerprint, color: Colors.white),
                      ),
                    ),

                  if (!_unlocked)
                    FloatingActionButton(
                      heroTag: 'pin_btn',
                      mini: true,
                      backgroundColor: const Color(0xFF111111),
                      onPressed: _isAuthenticating ? null : _showPinDialog,
                      child: const Icon(Icons.lock, color: Colors.white),
                    ),

                  // When unlocked: lock button
                  if (_unlocked)
                    FloatingActionButton(
                      heroTag: 'lock_btn',
                      mini: true,
                      backgroundColor: const Color(0xFF111111),
                      onPressed: _lock,
                      child: const Icon(Icons.lock_open, color: Colors.white),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}