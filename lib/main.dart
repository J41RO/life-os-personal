import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:io' show Platform, File, exit;
import 'core/di/injection_container.dart' as di;
import 'package:file_picker/file_picker.dart';

import 'core/services/auto_backup_service.dart';
import 'core/services/telemetry_service.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main(List<String> args) async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Check for emergency backup mode (used by uninstaller)
    if (args.contains('--backup-emergency')) {
      await _runEmergencyBackup();
      exit(0);
    }

    // Initialize SQLite FFI for desktop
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
/// 1. Tries Cloud Backup if Configured
/// 2. Fallbacks to Manual File Save
Future<void> _runEmergencyBackup() async {
  try {
    // Basic init needed for Services
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    await di.init();

    final prefs = di.sl<SharedPreferences>();
    final userId = prefs.getInt('current_user_id');
    final hasCloud = prefs.getString('google_auth_token') != null ||
        prefs.containsKey(
            'google_auth_data'); // Check if auth exists (simplified)

    print('Starting Emergency Backup...');

    if (hasCloud && userId != null) {
      print('Attempting Cloud Backup to Google Drive...');
      try {
        await di.sl<AutoBackupService>().performBackup(userId);
        print('Cloud Backup Successful!');
        return; // Success, we are done
      } catch (e) {
        print('Cloud Backup Failed: $e. Falling back to local...');
      }
    }

    // Fallback: Local Save
    print(' prompting for local backup...');
    final dbPath = await di.sl<AutoBackupService>().getDatabasePath();
    final dbFile = File(dbPath);

    if (await dbFile.exists()) {
      final now = DateTime.now();
      final dateStr =
          '${now.year}${now.month}${now.day}_${now.hour}${now.minute}';
      final fileName = 'LifeOS_Backup_$dateStr.db';

      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar Copia de Seguridad antes de Desinstalar',
        fileName: fileName,
        type: FileType.any,
      );

      if (result != null) {
        await dbFile.copy(result);
        print('Local Backup Saved to: $result');
      } else {
        print('User cancelled backup.');
      }
    } else {
      print('No database found to backup.');
    }
  } catch (e) {
    print('Critical Error during Emergency Backup: $e');
  }
}

/// Main application widget
class MyApp extends StatefulWidget {
  /// Constructor
  const MyApp({super.key});

  /// Helper to change theme from anywhere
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
    // Mobile: paused or detached.
    // Desktop: Some OS trigger this, others don't easily allow hook.
    // Detached is usually end of life.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _triggerAutoBackup();
    }
  }

  Future<void> _triggerAutoBackup() async {
    try {
      // Need user ID to encrypt. Ideally performBackup should handle 'current user' logic.
      // But AutoBackupService is low level.
      // We can get current user ID from SharedPreferences or UserBloc if available.
      // For now, let's assume we read from SharedPrefs where we might have stored 'last_user_id'
      // Or we inject UserBloc. But UserBloc is Bloc.
      // Let's modify AutoBackupService to not need UserID argument IF it can find it?
      // Or reading from SharedPrefs.
      final prefs = di.sl<SharedPreferences>();
      final userId =
          prefs.getInt('current_user_id'); // Assuming we store this on login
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
    return MaterialApp(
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
      home: const SplashScreen(),
    );
  }
}
