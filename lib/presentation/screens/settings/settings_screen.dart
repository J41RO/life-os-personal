import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../../main.dart';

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
      // TODO: Implementar UpdateUserEvent para cambiar currency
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

  Future<void> _exportData() async {
    try {
      // TODO: Implementar exportación real de datos
      final data = {
        'version': '0.7.8',
        'exportDate': DateTime.now().toIso8601String(),
        'currency': _selectedCurrency,
        'message': 'Export feature - Coming soon',
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/misfinanzas_export.json');
      await file.writeAsString(jsonString);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Datos exportados: ${file.path}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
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

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final jsonString = await file.readAsString();
        final data = jsonDecode(jsonString);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Archivo cargado: ${data['version'] ?? 'unknown'}'),
              backgroundColor: Colors.orange,
            ),
          );
        }

        // TODO: Implementar importación real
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
      // TODO: Implementar borrado real
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Borrado de datos - Próximamente'),
          backgroundColor: Colors.orange,
        ),
      );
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
            subtitle: 'v0.7.8',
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
