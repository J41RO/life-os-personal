import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../../injection_container.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Carga las configuraciones guardadas al crear el bloc
      create: (context) => sl<SettingsBloc>()..add(SettingsLoadRequested()),
      child: const SettingsView(),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  void _showResetConfirmation(BuildContext context) {
    context.read<SettingsBloc>().add(ResetFlowStarted());
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<SettingsBloc>(),
        child: BlocConsumer<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state.status == SettingsStatus.success) {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
          builder: (context, state) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: const Text(
                'RESET DE FÁBRICA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Esta acción borrará todos tus datos locales. Para continuar, es obligatorio realizar los siguientes respaldos:',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  _buildBackupStep(
                    '1. Google Drive (Cloud)',
                    state.googleDriveBackupDone,
                    state.status == SettingsStatus.backupInProgress &&
                        !state.googleDriveBackupDone,
                    state.status == SettingsStatus.failure &&
                            !state.googleDriveBackupDone
                        ? () => context.read<SettingsBloc>().add(
                            const BackupStarted(),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildBackupStep(
                    '2. Exportación Local (PC)',
                    state.localBackupDone,
                    state.status == SettingsStatus.backupInProgress &&
                        state.googleDriveBackupDone &&
                        !state.localBackupDone,
                    () => context.read<SettingsBloc>().add(
                      const BackupStarted(isLocal: true),
                    ),
                  ),
                  if (state.message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.message!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: state.status == SettingsStatus.loading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'CANCELAR',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      (state.googleDriveBackupDone &&
                          state.localBackupDone &&
                          state.status != SettingsStatus.loading)
                      ? () => context.read<SettingsBloc>().add(
                          FactoryResetRequested(),
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: state.status == SettingsStatus.loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('BORRAR TODO'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackupStep(
    String title,
    bool done,
    bool loading,
    VoidCallback? onStart,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(color: done ? Colors.greenAccent : Colors.white),
        ),
        if (done)
          const Icon(Icons.check_circle, color: Colors.greenAccent)
        else if (loading)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.greenAccent,
            ),
          )
        else if (onStart != null)
          IconButton(
            onPressed: onStart,
            icon: const Icon(Icons.refresh, color: Colors.orangeAccent),
            tooltip: 'Re-intentar',
          )
        else
          const SizedBox(width: 48, height: 48), // Spacer
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'CONFIGURACIÓN',
          style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Sección de seguridad con configuración de auto-lock
          _buildSectionHeader('SEGURIDAD'),
          const SizedBox(height: 16),
          _buildAutoLockSelector(context),
          const SizedBox(height: 32),
          _buildSectionHeader('SISTEMA'),
          const SizedBox(height: 16),
          _buildSettingsTile(
            icon: Icons.restore,
            title: 'Reset de Fábrica',
            subtitle: 'Borrar todos los datos y empezar de nuevo',
            trailing: const Icon(Icons.chevron_right, color: Colors.white24),
            onTap: () => _showResetConfirmation(context),
            isDanger: true,
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('ACERCA DE'),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'LIFE OS FINANCE - FOUNDER EDITION v0.9.8.1 BETA',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isDanger ? Colors.redAccent : Colors.greenAccent,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        trailing: trailing,
      ),
    );
  }

  /// Selector de tiempo de inactividad para auto-lock
  /// Permite elegir: 1, 5, 10, 15, 30 minutos o "Nunca" (desactivado)
  Widget _buildAutoLockSelector(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lock_clock, color: Colors.greenAccent),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bloqueo automático',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Bloquear después de inactividad',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Dropdown para seleccionar el tiempo
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D0D0D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: state.inactivityTimeout,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF1E1E1E),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.greenAccent,
                      ),
                      style: const TextStyle(color: Colors.white),
                      items: inactivityTimeoutOptions.entries.map((entry) {
                        return DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              color: entry.key == 0
                                  ? Colors.orangeAccent
                                  : Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          // Guardar el nuevo timeout en Settings
                          context.read<SettingsBloc>().add(
                            InactivityTimeoutChanged(value),
                          );
                          // Notificar al AuthBloc para reiniciar el timer
                          context.read<AuthBloc>().add(
                            AuthTimeoutUpdated(value),
                          );
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Info text
                Text(
                  state.inactivityTimeout == 0
                      ? 'La app nunca se bloqueará automáticamente'
                      : 'La app se bloqueará después de ${inactivityTimeoutOptions[state.inactivityTimeout]} sin actividad',
                  style: TextStyle(
                    color: state.inactivityTimeout == 0
                        ? Colors.orangeAccent.withValues(alpha: 0.7)
                        : Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
