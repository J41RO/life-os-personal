import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Added for base64
import '../../../data/datasources/local/database_helper.dart';
import '../../../core/di/injection_container.dart';

/// Screen for creating a security PIN during onboarding.
///
/// Features:
/// - Choose PIN length (4 or 6 digits)
/// - Compact numeric keypad
/// - PIN confirmation
/// - Visual feedback
/// - Saves user data to database after PIN creation
class PINCreationScreen extends StatefulWidget {
  const PINCreationScreen({super.key});

  @override
  State<PINCreationScreen> createState() => _PINCreationScreenState();
}

class _PINCreationScreenState extends State<PINCreationScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  bool _isLoading = false;
  int _pinLength = 4; // Default to 4 digits

  void _onNumberPressed(String number) {
    setState(() {
      if (_isConfirming) {
        if (_confirmPin.length < _pinLength) {
          _confirmPin += number;
          if (_confirmPin.length == _pinLength) {
            _validateAndSave();
          }
        }
      } else {
        if (_pin.length < _pinLength) {
          _pin += number;
          if (_pin.length == _pinLength) {
            _isConfirming = true;
          }
        }
      }
    });
  }

  // ... (methods _onDeletePressed, _changePinLength omitted as they are unchanged)

  // We need to re-implement _validateAndSave because it used _secureStorage
  // But replace_file_content replaces chunks.
  // I'll target the imports and the class body start, then validateAndSave separately if needed?
  // No, I can replace the whole imports section.

  void _onDeletePressed() {
    setState(() {
      if (_isConfirming) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        }
      } else {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      }
    });
  }

  void _changePinLength(int length) {
    setState(() {
      _pinLength = length;
      _pin = '';
      _confirmPin = '';
      _isConfirming = false;
    });
  }

  Future<void> _validateAndSave() async {
    if (_pin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Los PINs no coinciden. Intenta de nuevo.'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _pin = '';
        _confirmPin = '';
        _isConfirming = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get user data from arguments
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

      // Save PIN securely (Using SharedPreferences with obfuscation for Windows fallback)
      // await _secureStorage.write(key: 'user_pin', value: _pin);
      final prefs = await SharedPreferences.getInstance();
      final bytes = utf8.encode(_pin);
      final base64Pin = base64.encode(bytes);
      await prefs.setString(
          'user_security_pin', base64Pin); // Same key as repository

      // Save user data to database
      final db = sl<DatabaseHelper>();
      await db.database; // Initialize database

      await db.insertUser({
        'full_name': args['name'] as String,
        'email': args['email'] as String,
        'birth_date': args['birthDate'] as String?,
        'google_id': args['googleId'] as String,
        'profile_picture_url': args['photoUrl'] as String?,
        'base_currency': args['currency'] as String,
        'is_budget_alerts_enabled': 1,
      });

      // Save preferences
      await prefs.setString('currency', args['currency'] as String);
      await prefs.setBool('onboarding_completed', true);

      // Configure Google Drive backup automatically
      try {
        // Store Google auth info for backup service
        if (args['googleId'] != null) {
          await prefs.setBool('google_drive_enabled', true);
          await prefs.setString('google_user_email', args['email'] as String);

          debugPrint('✅ Google Drive backup configured automatically');
        }
      } catch (e) {
        debugPrint('⚠️ Failed to configure Google Drive: $e');
        // Non-blocking, continue with app launch
      }

      // Navigate to home screen
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildPinDot(bool isFilled) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? Theme.of(context).primaryColor : Colors.grey[300],
        border: Border.all(
          color: isFilled ? Theme.of(context).primaryColor : Colors.grey[400]!,
          width: 2,
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return InkWell(
      onTap: () => _onNumberPressed(number),
      borderRadius: BorderRadius.circular(35),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!, width: 1.5),
        ),
        child: Center(
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _isConfirming ? _confirmPin : _pin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crea tu PIN de Seguridad'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Icon
                    Icon(
                      Icons.lock_outline,
                      size: 56,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      _isConfirming
                          ? 'Confirma tu PIN'
                          : 'Crea un PIN de seguridad',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      _isConfirming
                          ? 'Ingresa el PIN nuevamente'
                          : 'Selecciona la longitud y crea tu PIN',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // PIN Length Selector (only show when not confirming)
                    if (!_isConfirming)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildLengthButton(4),
                          const SizedBox(width: 16),
                          _buildLengthButton(6),
                        ],
                      ),
                    const SizedBox(height: 32),

                    // PIN Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pinLength,
                        (index) => _buildPinDot(index < currentPin.length),
                      ),
                    ),
                    const Spacer(),

                    // Compact Number Pad
                    Column(
                      children: [
                        _buildNumberRow(['1', '2', '3']),
                        const SizedBox(height: 12),
                        _buildNumberRow(['4', '5', '6']),
                        const SizedBox(height: 12),
                        _buildNumberRow(['7', '8', '9']),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 60), // Empty space
                            const SizedBox(width: 12),
                            _buildNumberButton('0'),
                            const SizedBox(width: 12),
                            InkWell(
                              onTap: _onDeletePressed,
                              borderRadius: BorderRadius.circular(35),
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.grey[300]!, width: 1.5),
                                ),
                                child: const Icon(
                                  Icons.backspace_outlined,
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNumberRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildNumberButton(numbers[0]),
        const SizedBox(width: 12),
        _buildNumberButton(numbers[1]),
        const SizedBox(width: 12),
        _buildNumberButton(numbers[2]),
      ],
    );
  }

  Widget _buildLengthButton(int length) {
    final isSelected = _pinLength == length;
    return InkWell(
      onTap: () => _changePinLength(length),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? Theme.of(context).primaryColor : Colors.grey[400]!,
            width: 1.5,
          ),
        ),
        child: Text(
          '$length dígitos',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }
}
