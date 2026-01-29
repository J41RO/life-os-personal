import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/presentation/widgets/numeric_keypad.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

class LockScreen extends StatefulWidget {
  final UserProfile user;
  final int pinLength;

  const LockScreen({super.key, required this.user, required this.pinLength});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _enteredPin = '';
  String? _errorMessage;

  void _onDigitPressed(String digit) {
    if (_enteredPin.length < widget.pinLength) {
      setState(() {
        _enteredPin += digit;
        _errorMessage = null;
      });

      if (_enteredPin.length == widget.pinLength) {
        context.read<AuthBloc>().add(AuthUnlockRequested(_enteredPin));
      }
    }
  }

  void _onDeletePressed() {
    setState(() {
      if (_enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _errorMessage = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        } else if (state is AuthError && state.message == 'PIN incorrecto') {
          setState(() {
            _enteredPin = '';
            _errorMessage = 'PIN incorrecto. Intenta de nuevo.';
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              // Profile Photo or Icon
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white10,
                child: Icon(Icons.lock_outline, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              Text(
                'Hola, ${widget.user.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ingresa tu PIN para continuar',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
              const SizedBox(height: 40),
              // PIN Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:
                    List.generate(
                      _enteredPin.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ) +
                    List.generate(
                      (widget.pinLength - _enteredPin.length).clamp(
                        0,
                        widget.pinLength,
                      ),
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                      ),
                    ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 20,
                child: _errorMessage != null
                    ? Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                      )
                    : null,
              ),
              const Spacer(),
              // Numeric Keypad
              NumericKeypad(
                onDigitPressed: _onDigitPressed,
                onDeletePressed: _onDeletePressed,
                color: Colors.white,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
