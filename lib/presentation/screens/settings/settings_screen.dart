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

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Borrar Todos los Datos'),
        content: const Text(
          '¿Estás seguro de que deseas borrar TODOS los datos?\n\n'
          'Esta acción NO se puede deshacer.\n\n'
          'Se eliminarán:\n'
          '• Todas las transacciones\n'
          '• Todas las cuentas\n'
          '• Todas las categorías\n'
          '• Configuraciones',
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
            child: const Text('Borrar Todo'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        // 1. Borrar DB
        await DatabaseHelper.instance.deleteAllData();

        if (!mounted) return;

        // 2. Resetear Blocs vinculados a datos de usuario
        context.read<UserBloc>().add(
            const GetCurrentUserEvent()); // Recargar (creará usuario default si no existe)
        // Idealmente también resetear AccountBloc, TransactionBloc, etc.
        // O pedir reinicio de App.

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Todos las transacciones y cuentas han sido borradas.'),
            backgroundColor: Colors.red,
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
            title: 'Borrar Todos los Datos',
            subtitle: 'Eliminar todas las transacciones y cuentas',
            trailing: const Icon(Icons.chevron_right),
            onTap: _deleteAllData,
            textColor: Colors.red,
          ),

          const SizedBox(height: 32),

          // ACERCA DE
          _buildSectionHeader('ACERCA DE'),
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
