import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_event.dart';
import '../../bloc/user/user_state.dart';
import '../onboarding/onboarding_screen.dart';
import '../home/home_screen.dart';
import 'bloc/splash_bloc.dart';
import 'bloc/splash_event.dart';
import 'bloc/splash_state.dart';
import 'package:personal_finance/features/monitoring/presentation/widgets/mandatory_update_screen.dart';
import 'package:personal_finance/features/monitoring/presentation/widgets/optional_update_dialog.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashBloc>()..add(const AppStarted()),
      child: const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashBlockUpdate) {
          // Caso A: Bloqueo Total -> Navegar y matar ruta anterior
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MandatoryUpdateScreen()),
          );
        } else if (state is SplashShowUpdateMessage) {
          // Caso B: Aviso Opcional
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => OptionalUpdateDialog(
              version: state.latestVersion,
              onLaterPressed: () {
                Navigator.pop(dialogContext); // Cerrar dialogo
                // MANUAL HANDOVER: Iniciar Auth Check
                _initUserCheck(context);
              },
              onUpdatePressed: () {
                // TODO: Implement update URL launch
              },
            ),
          );
        } else if (state is SplashDone) {
          // Caso C: Todo OK -> Iniciar Auth Check inmediatamente
          if (state.canNavigate) {
            _initUserCheck(context);
          }
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Icon(
                Icons.account_balance_wallet,
                size: 100,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Life OS Finance Personal',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
              const Spacer(),
              const Text(
                'by MeStocker',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'v1.0.0', // TODO: Get from PackageInfo
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _initUserCheck(BuildContext context) {
    // Navigate to UserSessionCheck wrapper which provides the UserBloc
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const UserSessionCheck()),
    );
  }
}

class UserSessionCheck extends StatelessWidget {
  const UserSessionCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserBloc>()..add(const GetCurrentUserEvent()),
      child: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoaded) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (state is UserEmpty) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
            );
          }
        },
        builder: (context, state) {
          if (state is UserError) {
            return Scaffold(
              body: Center(
                child: Text('Error: ${state.message}'), // Simple error display
              ),
            );
          }
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        },
      ),
    );
  }
}
