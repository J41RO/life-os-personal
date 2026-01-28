import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_event.dart';
import '../../bloc/user/user_state.dart';
import '../onboarding/welcome_screen.dart';
import '../home/home_screen.dart';
import 'bloc/splash_bloc.dart';
import 'bloc/splash_event.dart';
import 'bloc/splash_state.dart';
import 'package:personal_finance/features/monitoring/presentation/widgets/mandatory_update_screen.dart';
// import 'package:personal_finance/features/monitoring/presentation/widgets/optional_update_dialog.dart'; // Removed
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../features/update/presentation/dialogs/update_download_dialog.dart';
import '../../../../features/update/data/services/update_checker_service.dart';
import '../../bloc/security/security_bloc.dart';
import '../../bloc/security/security_event.dart';
import '../../bloc/security/security_state.dart';
import '../security/lock_screen.dart';
import '../../../data/datasources/local/database_helper.dart';
import '../founders/founders_welcome_screen.dart';
import '../founders/founders_join_screen.dart';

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

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _version = 'v${packageInfo.version}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashBlockUpdate) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MandatoryUpdateScreen()),
          );
        } else if (state is SplashShowUpdateMessage) {
          // Convert simple version string to UpdateInfo for the new dialog
          // Note: SplashBloc only gives us version string. Ideally SplashBloc should return full UpdateInfo.
          // For now, we construct a partial UpdateInfo or better, trigger UpdateBloc to check again?
          // Or just show the new dialog with limited info?
          // Since UpdateDownloadDialog REQUIRES UpdateInfo with changelog etc,
          // we might want to change SplashLogic to use UpdateBloc instead of its own logic.
          // BUT, to be quick:
          showUpdateDialog(
            context,
            UpdateInfo(
              version: state.latestVersion,
              downloadUrl: 'https://www.mestocker.com', // Default fallback
              releaseNotes:
                  'Nueva versión disponible. Recomendamos actualizar.',
              isMandatory: false,
            ),
          ).then((_) {
            if (context.mounted) _initUserCheck(context);
          }); // Continue when dialog closes
        } else if (state is SplashDone) {
          if (state.canNavigate) {
            _initUserCheck(context);
          }
        } else if (state is SplashFoundersSuccess) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) =>
                  FoundersWelcomeScreen(slotNumber: state.slotNumber),
            ),
          );
        } else if (state is SplashFoundersAvailable) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const FoundersJoinScreen(),
            ),
          );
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

              // MIGRATION STATUS STREAM
              StreamBuilder<String>(
                stream: DatabaseHelper.instance.migrationStatus,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    return Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          snapshot.data!,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Colors.blueGrey,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  }
                  return const CircularProgressIndicator();
                },
              ),

              const Spacer(),
              const Text(
                'by MeStocker',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                _version.isEmpty ? 'Loading...' : _version,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _initUserCheck(BuildContext context) {
    if (!context.mounted) return;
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
            // User exists, now check security
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const SecurityCheckScreen()),
            );
          } else if (state is UserEmpty) {
            // New user - show Google Sign-In welcome screen
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            );
          }
        },
        builder: (context, state) {
          if (state is UserError) {
            return Scaffold(
              body: Center(
                child: Text('Error: ${state.message}'),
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

class SecurityCheckScreen extends StatelessWidget {
  const SecurityCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SecurityBloc>()..add(const CheckAuthStatus()),
      child: BlocListener<SecurityBloc, SecurityState>(
        listener: (context, state) {
          if (state is SecurityLocked) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                        create: (_) => sl<SecurityBloc>()
                          ..add(
                              const CheckAuthStatus()), // Re-check or just init
                        child: const LockScreen(mode: LockScreenMode.verify),
                      )),
            );
          } else if (state is SecurityUnauthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                        create: (_) => sl<SecurityBloc>(),
                        child: const LockScreen(mode: LockScreenMode.create),
                      )),
            );
          } else if (state is SecurityError) {
            // Fail open: If security check fails (e.g., plugin not found),
            // allow access but warn or log. For MVP/User experience, go to Home.
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
        },
        child: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
