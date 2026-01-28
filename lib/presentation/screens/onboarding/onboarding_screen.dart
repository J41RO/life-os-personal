import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_event.dart';
import '../../bloc/user/user_state.dart';
import '../home/home_screen.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/founders_service.dart';
import '../founders/founders_welcome_screen.dart';

/// Screen for new user onboarding
class OnboardingScreen extends StatelessWidget {
  /// Constructor for OnboardingScreen
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserBloc>(),
      child: const OnboardingView(),
    );
  }
}

/// View content for Onboarding
class OnboardingView extends StatefulWidget {
  /// Constructor for OnboardingView
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedCountry = 'Colombia';
  String _selectedCurrency = 'COP';

  final List<String> _countries = [
    'Colombia',
    'México',
    'Argentina',
    'Chile',
    'Perú',
    'Venezuela',
    'España',
    'Estados Unidos',
  ];

  final Map<String, String> _currencies = {
    'COP': 'Peso Colombiano (COP)',
    'MXN': 'Peso Mexicano (MXN)',
    'ARS': 'Peso Argentino (ARS)',
    'CLP': 'Peso Chileno (CLP)',
    'PEN': 'Sol Peruano (PEN)',
    'VES': 'Bolívar (VES)',
    'EUR': 'Euro (EUR)',
    'USD': 'Dólar (USD)',
  };

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Selecciona tu fecha de nacimiento',
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _createUser() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona tu fecha de nacimiento'),
          ),
        );
        return;
      }

      // Show loading indicator
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        // 1. Check Founders program status
        final foundersService = sl<FoundersService>();
        final foundersStatus = await foundersService.checkStatus();

        // 2. Get or create device UUID
        final prefs = sl<SharedPreferences>();
        String? deviceUuid = prefs.getString('device_uuid');
        if (deviceUuid == null) {
          deviceUuid = const Uuid().v4();
          await prefs.setString('device_uuid', deviceUuid);
        }

        // 3. Attempt to claim Founder slot if program is open
        ClaimResult? claimResult;
        if (foundersStatus.isOpen) {
          claimResult = await foundersService.claimFounderSlot(
            deviceUuid,
            name: _nameController.text.trim(),
            email: null, // Optional: could add email field to onboarding
          );
        }

        // Close loading dialog
        if (mounted) Navigator.of(context).pop();

        // 4. Create user (backend will recognize Founder status via device UUID)
        if (mounted) {
          context.read<UserBloc>().add(
                CreateUserEvent(
                  fullName: _nameController.text.trim(),
                  birthDate: _selectedDate!,
                  country: _selectedCountry,
                  currency: _selectedCurrency,
                ),
              );
        }

        // 5. Show Founders welcome if successful
        if (claimResult?.success == true && mounted) {
          // Wait for user creation to complete, then show welcome
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FoundersWelcomeScreen(
                    slotNumber: claimResult!.slot!,
                  ),
                ),
              );
            }
          });
        }
      } catch (e) {
        // Close loading dialog if still open
        if (mounted) Navigator.of(context).pop();

        // On error, proceed with normal user creation (fallback to STANDARD)
        if (mounted) {
          context.read<UserBloc>().add(
                CreateUserEvent(
                  fullName: _nameController.text.trim(),
                  birthDate: _selectedDate!,
                  country: _selectedCountry,
                  currency: _selectedCurrency,
                ),
              );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('¡Perfil creado exitosamente!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (state is UserError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is UserLoading;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          size: 100,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '¡Bienvenido!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Crea tu perfil para comenzar',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Colors.grey,
                                  ),
                        ),
                        const SizedBox(height: 32),
                        // Google Sign In Button
                        ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () {
                                  context
                                      .read<UserBloc>()
                                      .add(const SignInWithGoogleEvent());
                                },
                          icon: Image.asset(
                            'assets/icon/google_logo.png',
                            height: 24,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.login),
                          ),
                          label: const Text(
                            'Continuar con Google',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('O crea un perfil local'),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Nombre completo
                        TextFormField(
                          key: const Key('onboarding_name'),
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre completo',
                            hintText: 'Ej: Juan Pérez',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor ingresa tu nombre';
                            }
                            if (value.trim().length < 2) {
                              return 'El nombre debe tener al menos 2 caracteres';
                            }
                            return null;
                          },
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        // Fecha de nacimiento
                        InkWell(
                          key: const Key('onboarding_date_picker'),
                          onTap: isLoading ? null : () => _selectDate(context),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Fecha de nacimiento',
                              prefixIcon: Icon(Icons.calendar_today),
                              border: OutlineInputBorder(),
                            ),
                            child: Text(
                              _selectedDate == null
                                  ? 'Selecciona tu fecha'
                                  : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // País
                        DropdownButtonFormField<String>(
                          // ignore: deprecated_member_use
                          value: _selectedCountry,
                          decoration: const InputDecoration(
                            labelText: 'País',
                            prefixIcon: Icon(Icons.flag),
                            border: OutlineInputBorder(),
                          ),
                          items: _countries.map((country) {
                            return DropdownMenuItem(
                              value: country,
                              child: Text(country),
                            );
                          }).toList(),
                          onChanged: isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedCountry = value!;
                                  });
                                },
                        ),
                        const SizedBox(height: 16),
                        // Moneda
                        DropdownButtonFormField<String>(
                          // ignore: deprecated_member_use
                          value: _selectedCurrency,
                          decoration: const InputDecoration(
                            labelText: 'Moneda',
                            prefixIcon: Icon(Icons.attach_money),
                            border: OutlineInputBorder(),
                          ),
                          items: _currencies.entries.map((entry) {
                            return DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedCurrency = value!;
                                  });
                                },
                        ),
                        const SizedBox(height: 32),
                        // Botón crear perfil
                        ElevatedButton(
                          key: const Key('onboarding_submit'),
                          onPressed: isLoading ? null : _createUser,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Crear Perfil',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                        const SizedBox(height: 48),
                        // Version Info Footer
                        Center(
                          child: Text(
                            'v${AppConstants.appVersion} • ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')} ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade400,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
