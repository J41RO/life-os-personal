import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../bloc/user/user_event.dart'; // Importante para LoadUserEvent
import '../../../data/datasources/local/database_helper.dart'; // Importante para deleteAllData
import '../../../main.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'exchange_rates_screen.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/usecases/transaction/export_transactions_usecase.dart';
import '../../../domain/usecases/settings/backup_database_usecase.dart';
import '../../../domain/usecases/settings/restore_database_usecase.dart';
import '../../../core/di/injection_container.dart'; // Para 'sl'
import '../../../core/errors/failures.dart'; // Para Failure
import '../../widgets/password_dialog.dart';
import '../recurring/recurring_list_screen.dart';
import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/payee/payee_bloc.dart';
import '../../bloc/backup/backup_bloc.dart';
import '../../../core/services/auto_backup_service.dart';
import '../../../../features/update/presentation/bloc/update_bloc.dart';
import '../../../../features/update/presentation/bloc/update_state.dart';
import '../../../../features/update/presentation/dialogs/update_download_dialog.dart';
import '../../../core/services/telemetry_service.dart';
import '../../../core/services/feedback_service.dart'; // Importante
import '../../../core/services/uninstall_service.dart';

/// Screen for managing application settings.
class SettingsScreen extends StatefulWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedTheme = 'system'; // light, dark, system
  String _selectedCurrency = 'COP';
  String _selectedLocale = 'system';
  String _version = 'v1.0.0';

  final List<String> _currencies = [
    'COP',
    'USD',
    'EUR',
    'GBP',
    'MXN',
    'ARS',
    'CLP',
    'PEN',
    'BRL'
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    // Check cloud status on open
    context.read<BackupBloc>().add(CheckBackupStatusEvent());
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedTheme = prefs.getString('theme') ?? 'system';
      _selectedCurrency = prefs.getString('currency') ?? 'COP';
      _selectedLocale = prefs.getString('locale') ?? 'system';

      // Sync with global formatter
      CurrencyFormatter.setGlobalLocale(
          _selectedLocale == 'system' ? null : _selectedLocale);
    });

    // Cargar versión
    PackageInfo.fromPlatform().then((packageInfo) {
      if (mounted) {
        setState(() {
          _version = 'v${packageInfo.version}';
        });
      }
    });
  }

  Future<Map<String, dynamic>> _getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'deviceUuid': prefs.getString('device_uuid') ?? 'No disponible',
      'isFounder': prefs.getBool('is_founder') ?? false,
      'founderSlot': prefs.getInt('founder_slot'),
    };
  }

  Future<void> _saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    setState(() {
      _selectedTheme = theme;
    });

    ThemeMode mode;
    switch (theme) {
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      default:
        mode = ThemeMode.system;
    }

    if (mounted) {
      MyApp.changeTheme(context, mode);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tema actualizado'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _saveCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', currency);

    if (!mounted) return;

    setState(() {
      _selectedCurrency = currency;
    });

    // Actualizar usuario en DB
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<UserBloc>().add(UpdateUserProfileEvent(
            userId: userState.user.id!,
            currency: currency,
          ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Moneda actualizada'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _saveLocale(String locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale);

    // Update global formatter
    // If 'system', set null to let CurrencyFormatter decide based on currency
    CurrencyFormatter.setGlobalLocale(locale == 'system' ? null : locale);

    if (!mounted) return;

    setState(() {
      _selectedLocale = locale;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Formato regional actualizado'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _exportData() async {
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        throw Exception('Usuario no cargado');
      }

      // 1. Generar CSV
      final exportUseCase = sl<ExportTransactionsUseCase>();
      final result = await exportUseCase(userState.user.id!);

      result.fold(
        (Failure failure) => throw Exception(failure.message),
        (String csvContent) async {
          // 2. Seleccionar donde guardar
          final String? outputFile = await FilePicker.platform.saveFile(
            dialogTitle: 'Guardar Reporte de Transacciones',
            fileName:
                'transacciones_${DateTime.now().toIso8601String().split('T')[0]}.csv',
            type: FileType.custom,
            allowedExtensions: ['csv'],
          );

          if (outputFile != null) {
            // 3. Escribir archivo
            final file = File(outputFile);
            await file.writeAsString(csvContent);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Datos exportados exitosamente a: $outputFile'),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createBackup() async {
    try {
      // 1. Elegir ruta de destino
      final String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar Copia de Seguridad',
        fileName:
            'misfinanzas_backup_${DateTime.now().toIso8601String().split('T')[0]}.db',
        type: FileType
            .any, // .db no siempre es reconocido, any is safer for saveFile
      );

      if (outputFile != null) {
        // 2. Ejecutar Backup
        final backupUseCase = sl<BackupDatabaseUseCase>();
        final result = await backupUseCase(outputFile);

        if (!mounted) return;

        result.fold(
          (failure) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al crear backup: ${failure.message}'),
              backgroundColor: Colors.red,
            ),
          ),
          (path) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Backup creado exitosamente en: $path'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'db', 'sqlite'], // Allow DB
      );

      if (!mounted) return;

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final extension = path.split('.').last.toLowerCase();

        if (extension == 'db' || extension == 'sqlite') {
          // RESTORE BACKUP FLOW
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('⚠️ Restaurar Copia de Seguridad'),
              content: const Text(
                'Al restaurar, se reemplazarán TODOS los datos actuales con los del archivo seleccionado.\n\n'
                'Esta acción no se puede deshacer.\n\n'
                'La aplicación se reiniciará los datos del usuario después de restaurar.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Restaurar'),
                ),
              ],
            ),
          );

          if (confirmed == true) {
            final restoreUseCase = sl<RestoreDatabaseUseCase>();
            final restoreResult = await restoreUseCase(path);

            restoreResult.fold((failure) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Error al restaurar: ${failure.message}'),
                      backgroundColor: Colors.red),
                );
              }
            }, (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Restauración exitosa. Recargando datos...'),
                      backgroundColor: Colors.green),
                );

                // Force reload of user and data
                // Ideally we should restart the app, but triggering a User Load might be enough for a hot reload feel
                context.read<UserBloc>().add(const GetCurrentUserEvent());
              }
            });
          }
        } else {
          // JSON IMPORT FLOW (Legacy/Placeholder)
          final file = File(path);
          final jsonString = await file.readAsString();
          final data = jsonDecode(jsonString);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('Archivo cargado: ${data['version'] ?? 'unknown'}'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al importar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showFeedbackDialog() async {
    final messageController = TextEditingController();
    FeedbackType selectedType = FeedbackType.bug;
    String? base64Screenshot;
    String? fileName;

    final deviceUuid =
        (await SharedPreferences.getInstance()).getString('device_uuid');

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Enviar Feedback'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<FeedbackType>(
                // ignore: deprecated_member_use
                value: selectedType,
                items: const [
                  DropdownMenuItem(
                      value: FeedbackType.bug, child: Text('🐛 Bug/Error')),
                  DropdownMenuItem(
                      value: FeedbackType.suggestion,
                      child: Text('💡 Sugerencia')),
                  DropdownMenuItem(
                      value: FeedbackType.general, child: Text('💬 General')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => selectedType = v);
                },
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: messageController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Mensaje',
                  hintText: 'Describe el problema o sugerencia...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.image,
                        allowMultiple: false,
                      );

                      if (result != null && result.files.single.path != null) {
                        final file = File(result.files.single.path!);
                        final bytes = await file.readAsBytes();
                        // simplistic checks; for web or complex cases use bytes
                        final b64 = base64Encode(bytes);

                        setState(() {
                          fileName = result.files.single.name;
                          base64Screenshot = b64;
                        });
                      }
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Adjuntar Captura'),
                  ),
                  const SizedBox(width: 8),
                  if (fileName != null)
                    Expanded(
                      child: Text(
                        fileName!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () async {
                  if (messageController.text.isEmpty) return;

                  if (!context.mounted) return;
                  Navigator.pop(dialogContext); // Close dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enviando feedback...')));

                  try {
                    await sl<FeedbackService>().sendFeedback(
                      deviceUuid: deviceUuid ?? 'unknown',
                      type: selectedType,
                      message: messageController.text,
                      screenshot: base64Screenshot,
                    );

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('¡Feedback enviado!'),
                      backgroundColor: Colors.green,
                    ));
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 5),
                    ));
                  }
                },
                child: const Text('Enviar')),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Restablecer de Fábrica'),
        content: const Text(
          '¿Estás seguro de que desea RESTABLECER COMPLETAMENTE la aplicación?\n\n'
          'Esta acción es IRREVERSIBLE y eliminará:\n'
          '• Todas las transacciones y cuentas\n'
          '• Configuraciones y Preferencias\n'
          '• PIN de seguridad y Credenciales\n'
          '• Estado de Licencia (se verificará nuevamente)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('BORRAR TODO'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        // 1. Borrar DB
        await DatabaseHelper.instance.deleteAllData();

        // 2. Borrar Preferencias (PIN, Token, Config)
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aplicación restablecida de fábrica.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );

        // 3. Reiniciar navegación a Splash/Welcome
        // Small delay to let snackbar show? No, restart immediately is better UX for reset.
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al borrar datos: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _uninstallApp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🧨 Desinstalar Aplicación'),
        content: const Text(
          '¿Estás seguro de que quieres desinstalar Life OS Finance?\n\n'
          '🔐 PROCESO SEGURO:\n'
          '1. Se subirá una copia de seguridad OBLIGATORIA a tu Google Drive.\n'
          '2. Si el backup falla, la desinstalación se cancela.\n'
          '3. Si el backup es exitoso, se borrará la aplicación y todos sus datos locales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Desinstalar de forma Segura'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Verificando Google Drive y subiendo backup seguro...'),
              Text('NO cierres la aplicación.', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );

      try {
        final error = await sl<UninstallService>().initiateSelfDestruct();
        if (!mounted) return;
        Navigator.pop(context); // Close loading

        if (error != null) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('❌ Desinstalación Abortada'),
              content: Text(
                  'Error de seguridad:\n$error\n\nNo se desinstalará la app.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Entendido'))
              ],
            ),
          );
        } else {
          // Success usually kills the app
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Close loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error crítico: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // PERFIL DE USUARIO
          _buildSectionHeader('PERFIL DE USUARIO'),
          const SizedBox(height: 8),
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              if (state is UserLoaded) {
                return FutureBuilder<Map<String, dynamic>>(
                  future: _getUserInfo(),
                  builder: (context, snapshot) {
                    final deviceUuid =
                        snapshot.data?['deviceUuid'] ?? 'Cargando...';
                    final isFounder = snapshot.data?['isFounder'] ?? false;
                    final founderSlot = snapshot.data?['founderSlot'];

                    return Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                  child: Text(
                                    state.user.fullName.isNotEmpty
                                        ? state.user.fullName[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.user.fullName,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (isFounder && founderSlot != null)
                                        Container(
                                          margin: const EdgeInsets.only(top: 4),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF59E0B)
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: const Color(0xFFF59E0B),
                                            ),
                                          ),
                                          child: Text(
                                            '★ FOUNDER #$founderSlot',
                                            style: const TextStyle(
                                              color: Color(0xFFF59E0B),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                Icon(Icons.devices,
                                    size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Device ID: ${deviceUuid.substring(0, 12)}...',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ),
          const SizedBox(height: 24),

          // APARIENCIA
          _buildSectionHeader('APARIENCIA'),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.palette,
            title: 'Tema',
            trailing: DropdownButton<String>(
              value: _selectedTheme,
              items: const [
                DropdownMenuItem(value: 'light', child: Text('Claro')),
                DropdownMenuItem(value: 'dark', child: Text('Oscuro')),
                DropdownMenuItem(value: 'system', child: Text('Sistema')),
              ],
              onChanged: (value) {
                if (value != null) _saveTheme(value);
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.notifications,
            title: 'Notificaciones de Presupuesto',
            subtitle: 'Alerta al llegar al 80% y 100%',
            trailing: BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                if (state is UserLoaded) {
                  return Switch(
                    value: state.user.isBudgetAlertsEnabled,
                    onChanged: (value) {
                      context.read<UserBloc>().add(UpdateUserProfileEvent(
                            userId: state.user.id!,
                            isBudgetAlertsEnabled: value,
                          ));
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.attach_money,
            title: 'Moneda',
            trailing: DropdownButton<String>(
              value: _selectedCurrency,
              items: _currencies.map((currency) {
                return DropdownMenuItem(
                  value: currency,
                  child: Text(currency),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) _saveCurrency(value);
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.format_list_numbered,
            title: 'Formato Regional',
            subtitle: 'Separador de decimales',
            trailing: DropdownButton<String>(
              value: _selectedLocale,
              items: const [
                DropdownMenuItem(
                  value: 'system',
                  child: Text('Automático (Según Moneda)'),
                ),
                DropdownMenuItem(
                  value: 'es_CO',
                  child: Text('1.000,00 (Coma)'),
                ),
                DropdownMenuItem(
                  value: 'en_US',
                  child: Text('1,000.00 (Punto)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) _saveLocale(value);
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.currency_exchange,
            title: 'Tasas de Cambio Manuales',
            subtitle: 'Configurar valor del dólar/euro manual',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ExchangeRatesScreen()),
              );
            },
          ),

          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.autorenew,
            title: 'Transacciones Recurrentes',
            subtitle: 'Administrar pagos y cobros automáticos',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final userState = context.read<UserBloc>().state;
              if (userState is UserLoaded) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MultiBlocProvider(
                      providers: [
                        BlocProvider(create: (_) => sl<RecurringBloc>()),
                        BlocProvider(
                            create: (_) =>
                                sl<AccountBloc>()), // Needed for list/add
                        BlocProvider(
                            create: (_) =>
                                sl<CategoryBloc>()), // Needed for list/add
                        BlocProvider(
                            create: (_) =>
                                sl<PayeeBloc>()), // Needed for list/add
                      ],
                      child: RecurringListScreen(userId: userState.user.id!),
                    ),
                  ),
                );
              }
            },
          ),

          const SizedBox(height: 32),

          // NUBE Y SEGURIDAD
          _buildSectionHeader('NUBE Y SEGURIDAD'),
          const SizedBox(height: 8),
          BlocBuilder<UserBloc, UserState>(
            builder: (context, userState) {
              if (userState is! UserLoaded) return const SizedBox();

              // We need to provide BackupBloc if not globally provided.
              // Assuming it will be provided in HomeScreen or globally.
              // For now, let's assume we consume it.
              // If not found, we should wrap this screen in provider (see navigation logic).

              return BlocConsumer<BackupBloc, BackupState>(
                listener: (context, state) {
                  if (state.status == CloudStatus.error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text(state.errorMessage ?? 'Error desconocido'),
                          backgroundColor: Colors.red),
                    );
                  } else if (state.status == CloudStatus.connected &&
                      state.lastBackupDate != null) {
                    // Just finished backup?
                    // Maybe show toast
                  }
                },
                builder: (context, state) {
                  final isConnected =
                      state.status != CloudStatus.disconnected &&
                          state.status != CloudStatus.checking;
                  final email = state.userEmail ?? 'No conectado';

                  return Column(
                    children: [
                      _buildSettingCard(
                        icon: Icons.cloud_queue,
                        title: 'Google Drive',
                        subtitle: isConnected
                            ? 'Conectado como $email'
                            : 'Desconectado',
                        trailing: state.status == CloudStatus.checking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : Switch(
                                value: isConnected,
                                onChanged: (val) {
                                  if (val) {
                                    context
                                        .read<BackupBloc>()
                                        .add(ConnectCloudEvent());
                                  } else {
                                    context
                                        .read<BackupBloc>()
                                        .add(DisconnectCloudEvent());
                                  }
                                },
                              ),
                      ),
                      if (isConnected) ...[
                        const SizedBox(height: 8),
                        _buildSettingCard(
                          icon: Icons.backup,
                          title: 'Copia de Seguridad',
                          subtitle: state.status == CloudStatus.backingUp
                              ? 'Subiendo...'
                              : (state.lastBackupDate != null
                                  ? 'Última: ${state.lastBackupDate.toString().split('.')[0]}'
                                  : 'Nunca'),
                          trailing: state.status == CloudStatus.backingUp
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : IconButton(
                                  icon: const Icon(Icons.upload),
                                  tooltip: 'Respaldar Ahora',
                                  onPressed: () async {
                                    final password = await showDialog<String>(
                                      context: context,
                                      builder: (context) =>
                                          const PasswordDialog(
                                        isRestore: false,
                                        title: 'Crear Copia de Seguridad',
                                        description:
                                            'Crea una contraseña. La necesitarás para restaurar.',
                                      ),
                                    );

                                    if (password != null && context.mounted) {
                                      context.read<BackupBloc>().add(
                                          CreateBackupEvent(
                                              userState.user.id!, password));
                                    }
                                  },
                                ),
                        ),
                        // [NEW] Toggle: Sincronizar al cerrar
                        const SizedBox(height: 8),
                        StatefulBuilder(builder: (context, setStateLocal) {
                          // Note: ideally this should be in a Bloc, but for simplicity:
                          // We use sl<AutoBackupService>() directly here or create a small widget
                          // Let's assume we can fetch it async.
                          return FutureBuilder<bool>(
                            future: Future.value(
                                sl<AutoBackupService>().isAutoBackupEnabled),
                            builder: (context, snapshot) {
                              final isAutoBackup = snapshot.data ?? false;
                              return _buildSettingCard(
                                icon: Icons.sync,
                                title: 'Sincronizar al cerrar',
                                subtitle: 'Respaldo automático al salir',
                                trailing: Switch(
                                  value: isAutoBackup,
                                  onChanged: (val) async {
                                    await sl<AutoBackupService>()
                                        .setAutoBackupEnabled(val);
                                    setStateLocal(() {}); // Rebuild local state
                                  },
                                ),
                              );
                            },
                          );
                        }),
                        const SizedBox(height: 8),
                        _buildSettingCard(
                          icon: Icons.download,
                          title: 'Restaurar de la Nube',
                          subtitle: state.status == CloudStatus.restoring
                              ? 'Descargando...'
                              : 'Reemplazar datos locales',
                          trailing: state.status == CloudStatus.restoring
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : IconButton(
                                  icon: const Icon(Icons.restore),
                                  tooltip: 'Restaurar',
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                              title: const Text(
                                                  '⚠️ ¿Restaurar Backup?'),
                                              content: const Text(
                                                  'Esto reemplazará TODOS los datos actuales con la versión de la nube. No se puede deshacer.'),
                                              actions: [
                                                TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            ctx, false),
                                                    child:
                                                        const Text('Cancelar')),
                                                ElevatedButton(
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                            backgroundColor:
                                                                Colors.red),
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            ctx, true),
                                                    child: const Text(
                                                        'Restaurar')),
                                              ],
                                            ));
                                    if (confirm == true && context.mounted) {
                                      final password = await showDialog<String>(
                                        context: context,
                                        builder: (context) =>
                                            const PasswordDialog(
                                          isRestore: true,
                                          title: 'Restaurar Copia',
                                          description:
                                              'Ingresa tu contraseña para desencriptar.',
                                        ),
                                      );

                                      if (password != null && context.mounted) {
                                        context.read<BackupBloc>().add(
                                            RestoreBackupEvent(
                                                userState.user.id!, password));
                                      }
                                    }
                                  },
                                ),
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
          // PRIVACIDAD
          const SizedBox(height: 32),
          _buildSectionHeader('PRIVACIDAD'),
          const SizedBox(height: 8),
          StatefulBuilder(
            builder: (context, setStateLocal) {
              return FutureBuilder<bool>(
                future: Future.value(sl<TelemetryService>().isTelemetryEnabled),
                builder: (context, snapshot) {
                  final isEnabled = snapshot.data ?? true;
                  return _buildSettingCard(
                    icon: Icons.analytics,
                    title: 'Enviar estadísticas anónimas',
                    subtitle:
                        'Ayuda a mejorar la app enviando datos de uso y errores.',
                    trailing: Switch(
                      value: isEnabled,
                      onChanged: (val) async {
                        await sl<TelemetryService>().setTelemetryEnabled(val);
                        setStateLocal(() {});

                        // Feedback
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(val
                                    ? 'Telemetría activada'
                                    : 'Telemetría desactivada'),
                                duration: const Duration(seconds: 1)),
                          );
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.feedback,
            title: 'Enviar Feedback',
            subtitle: 'Reportar bug o sugerir mejora',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFeedbackDialog(),
          ),

          const SizedBox(height: 32),

          // DATOS
          _buildSectionHeader('DATOS'),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.file_download,
            title: 'Exportar Datos',
            subtitle: 'Descargar todos tus datos en JSON',
            trailing: const Icon(Icons.chevron_right),
            onTap: _exportData,
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.file_upload,
            title: 'Importar Datos',
            subtitle: 'Cargar datos desde archivo JSON',
            trailing: const Icon(Icons.chevron_right),
            onTap: _importData,
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.save,
            title: 'Crear Copia de Seguridad',
            subtitle: 'Guardar archivo de base de datos (.db)',
            trailing: const Icon(Icons.chevron_right),
            onTap: _createBackup,
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.delete_forever,
            title: 'Restablecer de Fábrica',
            subtitle: 'Borrar todo: Datos, Claves y Configuración',
            trailing: const Icon(Icons.chevron_right),
            onTap: _deleteAllData,
            textColor: Colors.red,
          ),

          const SizedBox(height: 32),

          // ACERCA DE
          _buildSectionHeader('ACERCA DE'),
          const SizedBox(height: 8),
          // Update Checker
          BlocConsumer<UpdateBloc, UpdateState>(
            listenWhen: (previous, current) =>
                !current.isChecking &&
                (current.updateInfo != null ||
                    current.error != null ||
                    (previous.isChecking &&
                        current.updateInfo == null &&
                        current.error == null)),
            listener: (context, state) {
              if (state.updateInfo != null && !state.isDownloading) {
                showUpdateDialog(context, state.updateInfo!);
              } else if (state.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Error: ${state.error}'),
                      backgroundColor: Colors.red),
                );
              } else if (!state.isChecking &&
                  state.updateInfo == null &&
                  state.error == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Ya tienes la última versión'),
                      backgroundColor: Colors.green),
                );
              }
            },
            builder: (context, state) {
              return _buildSettingCard(
                icon: Icons.system_update,
                title: 'Buscar Actualizaciones',
                subtitle: state.isChecking
                    ? 'Buscando...'
                    : (state.updateInfo != null
                        ? 'Nueva versión disponible'
                        : 'Versión actual: $_version'),
                trailing: state.isChecking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.chevron_right),
                onTap: state.isChecking || state.isDownloading
                    ? null
                    : () =>
                        context.read<UpdateBloc>().add(CheckForUpdatesEvent()),
              );
            },
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.info,
            title: 'Versión',
            subtitle: _version,
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.person,
            title: 'Desarrollador',
            subtitle: 'Jairo Luis Colina Mesa, by MeStocker',
          ),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.code,
            title: 'Licencia',
            subtitle: 'MIT License',
          ),

          const SizedBox(height: 32),

          // ZONA DE PELIGRO
          _buildSectionHeader('ZONA DE PELIGRO'),
          const SizedBox(height: 8),
          _buildSettingCard(
            icon: Icons.dangerous,
            title: 'Desinstalar Aplicación',
            subtitle: 'Backup automático + Borrado completo',
            trailing: const Icon(Icons.chevron_right, color: Colors.red),
            onTap: _uninstallApp,
            textColor: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: textColor),
        title: Text(
          title,
          style: TextStyle(color: textColor),
        ),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
