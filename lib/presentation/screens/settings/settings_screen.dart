import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../../injection_container.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SettingsBloc>(),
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
              'LIFE OS FINANCE - FOUNDER EDITION v1.0.0',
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
}
