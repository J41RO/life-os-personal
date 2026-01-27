import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/security/security_bloc.dart';
import '../../bloc/security/security_event.dart';
import '../../bloc/security/security_state.dart';
import '../home/home_screen.dart';

enum LockScreenMode { verify, create }

class LockScreen extends StatefulWidget {
  final LockScreenMode mode;

  const LockScreen({super.key, this.mode = LockScreenMode.verify});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _currentPin = '';
  String _confirmPin = ''; // Only for create mode
  bool _isConfirming = false; // Only for create mode

  @override
  void initState() {
    super.initState();
    if (widget.mode == LockScreenMode.verify) {
      _triggerBiometric();
    }
  }

  void _triggerBiometric() {
    // Optional: Trigger biometrics automatically on load
    context.read<SecurityBloc>().add(const AuthenticateBiometrics());
  }

  void _onNumberPressed(String number) {
    if (_currentPin.length < 4) {
      setState(() {
        _currentPin += number;
      });
      _checkPinComplete();
    }
  }

  void _onDeletePressed() {
    if (_currentPin.isNotEmpty) {
      setState(() {
        _currentPin = _currentPin.substring(0, _currentPin.length - 1);
      });
    }
  }

  void _checkPinComplete() {
    if (_currentPin.length == 4) {
      if (widget.mode == LockScreenMode.verify) {
        context.read<SecurityBloc>().add(VerifyPin(_currentPin));
        _clearPin();
      } else {
        // Create Mode
        if (_isConfirming) {
          if (_currentPin == _confirmPin) {
            context.read<SecurityBloc>().add(SetPin(_currentPin));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Los PINs no coinciden. Intenta de nuevo.')),
            );
            setState(() {
              _isConfirming = false;
              _currentPin = '';
              _confirmPin = '';
            });
          }
        } else {
          // Move to confirm step
          setState(() {
            _confirmPin = _currentPin;
            _currentPin = '';
            _isConfirming = true;
          });
        }
      }
    }
  }

  void _clearPin() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          _currentPin = '';
        });
      }
    });
  }

  String _getTitle() {
    if (widget.mode == LockScreenMode.verify) return 'Ingresa tu PIN';
    if (_isConfirming) return 'Confirma tu nuevo PIN';
    return 'Crea un PIN de seguridad';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SecurityBloc, SecurityState>(
      listener: (context, state) {
        if (state is SecurityAuthenticated) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else if (state is SecurityLocked && state.isPinError) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN Incorrecto')),
          );
          // Logic to shake or clear pin is already handled by _clearPin mostly
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),
                const Icon(Icons.lock_outline, size: 60, color: Colors.blue),
                const SizedBox(height: 20),
                Text(
                  _getTitle(),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildPinDots(),
                if (state is SecurityError)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(state.message,
                        style: const TextStyle(color: Colors.red)),
                  ),
                const Spacer(),
                _buildNumpad(),
                const SizedBox(height: 30),
                if (widget.mode == LockScreenMode.verify)
                  TextButton.icon(
                      onPressed: () => context
                          .read<SecurityBloc>()
                          .add(const AuthenticateBiometrics()),
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Usar Biometría')),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:
                index < _currentPin.length ? Colors.blue : Colors.grey.shade300,
          ),
        );
      }),
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        _buildNumberRow(['1', '2', '3']),
        _buildNumberRow(['4', '5', '6']),
        _buildNumberRow(['7', '8', '9']),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 80), // Spacer for alignment
            _buildNumberButton('0'),
            Container(
              width: 80,
              alignment: Alignment.center,
              child: IconButton(
                onPressed: _onDeletePressed,
                icon: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNumberRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: numbers.map((n) => _buildNumberButton(n)).toList(),
    );
  }

  Widget _buildNumberButton(String number) {
    return Container(
      width: 80,
      height: 80,
      margin: const EdgeInsets.all(8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: const CircleBorder(),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        onPressed: () => _onNumberPressed(number),
        child: Text(
          number,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
