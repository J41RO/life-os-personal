import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:io' show Platform, File, exit, Directory;
import 'core/di/injection_container.dart' as di;
import 'package:file_picker/file_picker.dart';
import 'core/services/auto_backup_service.dart';
import 'core/services/telemetry_service.dart';
import 'presentation/bloc/backup/backup_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/update/presentation/bloc/update_bloc.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';
import 'presentation/screens/onboarding/welcome_screen.dart';
import 'presentation/screens/onboarding/complete_profile_screen.dart';
import 'presentation/screens/onboarding/currency_selection_screen.dart';
import 'presentation/screens/onboarding/pin_creation_screen.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/security/session_timeout_manager.dart';
import 'presentation/screens/security/lock_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main(List<String> args) async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Load environment variables (Secrets)
    await dotenv.load(fileName: ".env");

    // Check for emergency backup mode (used by uninstaller)
    if (args.contains('--backup-emergency')) {
      runApp(const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Realizando copia de seguridad...')),
        ),
      ));

      await Future.delayed(const Duration(milliseconds: 500));
      await _runEmergencyBackup();
      exit(0);
    }

    // Initialize SQLite FFI for desktop (Normal Mode)
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // Initialize dependency injection
    await di.init();

    // Initialize Telemetry
    try {
      final telemetry = di.sl<TelemetryService>();
      await telemetry.init();
      telemetry.trackSession(); // Fire and forget
    } catch (e) {
      debugPrint('Telemetry init failed: $e');
    }

    // Initialize date formatting
    await initializeDateFormatting('es', null);

    runApp(const MyApp());
  }, (error, stack) {
    debugPrint('Uncaught error: $error');
    try {
      di.sl<TelemetryService>().trackError(error, stack);
    } catch (_) {}
  });
}

/// Runs a backup before uninstallation
Future<void> _runEmergencyBackup() async {
  try {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    await di.init();

    final prefs = di.sl<SharedPreferences>();
    final hasCloud = prefs.getString('google_auth_token') != null ||
        prefs.containsKey('google_auth_data');

    debugPrint('Starting Emergency Backup...');

    if (hasCloud) {
      debugPrint('Cloud connection detected, checking status...');
      di.sl<BackupBloc>().add(CheckBackupStatusEvent());
    }

    try {
      final dbPath = await di.sl<AutoBackupService>().getDatabasePath();
      final dbFile = File(dbPath);

      if (await dbFile.exists()) {
        final now = DateTime.now();
        final dateStr =
            '${now.year}${now.month}${now.day}_${now.hour}${now.minute}';

        String? selectedDirectory;

        try {
          debugPrint('Opening Directory Picker...');
          selectedDirectory = await FilePicker.platform.getDirectoryPath(
            dialogTitle:
                'Selecciona dónde GUARDAR tu copia de seguridad (Antes de desinstalar)',
            lockParentWindow: true,
          );
        } catch (e) {
          debugPrint('File Picker Failed: $e');
        }

        final docsDir = Platform.environment['USERPROFILE'];
        final defaultBackupDir =
            Directory('$docsDir\\Documents\\LifeOS_Backups');

        final targetDir = selectedDirectory != null
            ? Directory(selectedDirectory)
            : defaultBackupDir;

        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }

        final backupFile =
            File('${targetDir.path}\\LifeOS_Backup_Emergency_$dateStr.db');

        await dbFile.copy(backupFile.path);
        debugPrint('Local Emergency Backup Saved to: ${backupFile.path}');
      }
    } catch (e) {
      debugPrint('Local File Backup Failed: $e');
    }
  } catch (e) {
    debugPrint('Critical Error during Emergency Backup: $e');
  }
}

/// Main application widget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void changeTheme(BuildContext context, ThemeMode themeMode) {
    final state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeTheme(themeMode);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _triggerAutoBackup();
    }
  }

  Future<void> _triggerAutoBackup() async {
    try {
      final prefs = di.sl<SharedPreferences>();
      final userId = prefs.getInt('current_user_id');
      if (userId != null) {
        await di.sl<AutoBackupService>().performBackup(userId);
      }
    } catch (e) {
      debugPrint('Auto backup trigger failed: $e');
    }
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeString = prefs.getString('theme') ?? 'system';
    setState(() {
      _themeMode = _getThemeModeFor(themeString);
    });
  }

  void changeTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  ThemeMode _getThemeModeFor(String theme) {
    switch (theme) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => di.sl<UpdateBloc>(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'MisFinanzas Personal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: _themeMode,
        builder: (context, child) {
          return SessionTimeoutManager(
            navigatorKey: navigatorKey,
            timeout: const Duration(minutes: 5),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/complete-profile': (context) => const CompleteProfileScreen(),
          '/currency-selection': (context) => const CurrencySelectionScreen(),
          '/pin-creation': (context) => const PINCreationScreen(),
          '/lock-verify': (context) =>
              const LockScreen(mode: LockScreenMode.verify),
        },
      ),
    );
  }
}
