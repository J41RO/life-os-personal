import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/update_checker_service.dart';
import '../bloc/update_bloc.dart';
import '../bloc/update_state.dart';

class UpdateDownloadDialog extends StatelessWidget {
  final String version;
  final String releaseNotes;
  final String downloadUrl;

  const UpdateDownloadDialog({
    super.key,
    required this.version,
    required this.releaseNotes,
    required this.downloadUrl,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateBloc, UpdateState>(
      listener: (context, state) {
        if (state.error != null) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.error}')),
          );
        }
      },
      builder: (context, state) {
        return AlertDialog(
          title: Text('Actualización Disponible: $version'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Novedades:'),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Text(releaseNotes),
                ),
              ),
              const SizedBox(height: 20),
              if (state.isDownloading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 10),
                const Text('Descargando actualización...'),
              ],
            ],
          ),
          actions: [
            if (!state.isDownloading) ...[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Más tarde'),
              ),
              FilledButton(
                onPressed: () {
                  context.read<UpdateBloc>().add(
                        DownloadUpdateEvent(downloadUrl),
                      );
                },
                child: const Text('Descargar e Instalar'),
              ),
            ],
          ],
        );
      },
    );
  }
}

// Function to show the dialog conveniently
void showUpdateDialog(BuildContext context, UpdateInfo info) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: context.read<UpdateBloc>(),
      child: UpdateDownloadDialog(
        version: info.version,
        releaseNotes: info.releaseNotes,
        downloadUrl: info.downloadUrl,
      ),
    ),
  );
}
