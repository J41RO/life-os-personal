import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/presentation/widgets/numeric_keypad.dart';

enum OnboardingStep { birthDate, createPin, confirmPin }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  OnboardingStep _currentStep = OnboardingStep.birthDate;
  DateTime? _selectedDate;
  String _pin = '';
  String _confirmPin = '';
  int _pinLength = 4;
  final PageController _pageController = PageController();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
      helpText: 'SELECCIONA TU FECHA DE NACIMIENTO',
      confirmText: 'ACEPTAR',
      cancelText: 'CANCELAR',
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _currentStep = OnboardingStep.createPin;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleDigit(String digit) {
    setState(() {
      if (_currentStep == OnboardingStep.createPin) {
        if (_pin.length < _pinLength) _pin += digit;
        if (_pin.length == _pinLength) {
          _currentStep = OnboardingStep.confirmPin;
          _pageController.nextPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      } else if (_currentStep == OnboardingStep.confirmPin) {
        if (_confirmPin.length < _pinLength) _confirmPin += digit;
      }
    });
  }

  void _handleDelete() {
    setState(() {
      if (_currentStep == OnboardingStep.createPin && _pin.isNotEmpty) {
        _pin = _pin.substring(0, _pin.length - 1);
      } else if (_currentStep == OnboardingStep.confirmPin) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          // Go back to create pin if confirming is empty and deleting
          _currentStep = OnboardingStep.createPin;
          _pin = _pin.substring(0, _pin.length - 1);
          _pageController.previousPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _submit(UserProfile user) {
    if (_pin == _confirmPin && _selectedDate != null) {
      context.read<AuthBloc>().add(
        AuthOnboardingCompleted(
          user: user,
          birthDate: _selectedDate!,
          pin: _pin,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Los PIN no coinciden. Intenta de nuevo.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      setState(() {
        _confirmPin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthOnboardingSuccess) {
            Navigator.of(
              context,
            ).pushReplacementNamed('/welcome', arguments: state.user.name);
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthOnboardingRequired) {
              final user = state.user;
              return SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      'FOUNDER EDITION',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Bienvenido, ${user.name}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w300,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildBirthDateStep(),
                          _buildPinStep('Crea tu PIN de seguridad', _pin),
                          _buildPinStep(
                            'Confirma tu PIN',
                            _confirmPin,
                            isLast: true,
                            onFinalize: () => _submit(user),
                          ),
                        ],
                      ),
                    ),
                    if (_currentStep != OnboardingStep.birthDate)
                      NumericKeypad(
                        onDigitPressed: _handleDigit,
                        onDeletePressed: _handleDelete,
                        color: theme.colorScheme.primary,
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildBirthDateStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.cake_outlined, size: 80, color: Colors.white24),
        const SizedBox(height: 20),
        const Text(
          'Para completar tu perfil,\nnecesitamos tu fecha de nacimiento',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 40),
        OutlinedButton(
          onPressed: () => _selectDate(context),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Theme.of(context).colorScheme.primary),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
          child: Text(
            _selectedDate == null
                ? 'SELECCIONAR FECHA'
                : DateFormat('dd / MM / yyyy').format(_selectedDate!),
          ),
        ),
      ],
    );
  }

  Widget _buildPinStep(
    String title,
    String currentPin, {
    bool isLast = false,
    VoidCallback? onFinalize,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
        const SizedBox(height: 10),
        if (!isLast)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLengthToggle(4),
              const SizedBox(width: 20),
              _buildLengthToggle(6),
            ],
          ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_pinLength, (index) {
            bool isFilled = index < currentPin.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFilled
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 40),
        if (isLast && currentPin.length == _pinLength)
          ElevatedButton(
            onPressed: onFinalize,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            ),
            child: const Text('FINALIZAR REGISTRO'),
          ),
      ],
    );
  }

  Widget _buildLengthToggle(int length) {
    bool isSelected = _pinLength == length;
    return GestureDetector(
      onTap: () => setState(() {
        _pinLength = length;
        _pin = '';
        _confirmPin = '';
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).colorScheme.primary),
        ),
        child: Text(
          '$length DÍGITOS',
          style: TextStyle(
            color: isSelected
                ? Colors.black
                : Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
