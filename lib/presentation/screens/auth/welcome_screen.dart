import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';

class WelcomeScreen extends StatefulWidget {
  final String userName;
  const WelcomeScreen({super.key, required this.userName});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<AuthBloc>().add(AuthCheckRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white24,
              size: 100,
            ),
            const SizedBox(height: 40),
            Text(
              '¡BIENVENIDO!',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
                letterSpacing: 8,
                fontWeight: FontWeight.w200,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.userName.toUpperCase(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 60),
            const CircularProgressIndicator(strokeWidth: 1),
            const SizedBox(height: 20),
            const Text(
              'Preparando tu espacio financiero...',
              style: TextStyle(color: Colors.white38, letterSpacing: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}
