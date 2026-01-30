import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:life_os_finance/injection_container.dart' as di;
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/presentation/screens/auth/login_screen.dart';
import 'package:life_os_finance/presentation/screens/home/home_screen.dart';
import 'package:life_os_finance/presentation/screens/splash/splash_screen.dart';
import 'package:life_os_finance/presentation/screens/auth/onboarding_screen.dart';
import 'package:life_os_finance/presentation/screens/auth/lock_screen.dart';
import 'package:life_os_finance/presentation/screens/auth/welcome_screen.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/presentation/bloc/transactions/transaction_bloc.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/budget/budget_bloc.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_bloc.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => di.sl<AuthBloc>()),
        BlocProvider(create: (context) => di.sl<DashboardBloc>()),
        BlocProvider(create: (context) => di.sl<TransactionBloc>()),
        BlocProvider(create: (context) => di.sl<CategoryBloc>()),
        BlocProvider(create: (context) => di.sl<BudgetBloc>()),
        BlocProvider(create: (context) => di.sl<NotificationBloc>()),
      ],
      child: Listener(
        onPointerDown: (_) {
          di.sl<AuthBloc>().add(AuthInteractionDetected());
        },
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLocked) {
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                '/lock',
                (route) => false,
                arguments: {'user': state.user, 'pinLength': state.pinLength},
              );
            } else if (state is Unauthenticated) {
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            } else if (state is Authenticated) {
              // Navigation to /home is handled locally by Splash and Lock screens
              // to ensure context-aware navigation and avoid ModalRoute null errors.
            }
          },
          child: MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Life OS Finance',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.teal,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('es', 'ES'), Locale('en', 'US')],
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginScreen(),
              '/home': (context) => const HomeScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              '/lock': (context) {
                final args =
                    ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>;
                return LockScreen(
                  user: args['user'] as UserProfile,
                  pinLength: args['pinLength'] as int,
                );
              },
              '/welcome': (context) {
                final args =
                    ModalRoute.of(context)!.settings.arguments as String;
                return WelcomeScreen(userName: args);
              },
            },
          ),
        ),
      ),
    );
  }
}
