import 'package:flutter/material.dart';
import '../../domain/entities/update_release.dart';
import '../../data/services/update_service.dart';

/// Dialog que muestra información de una actualización disponible
/// Permite al usuario actualizar ahora o posponerlo
class UpdateDialog extends StatefulWidget {
  final UpdateRelease updateRelease;
  final String currentVersion;
  final UpdateService updateService;

  const UpdateDialog({
    super.key,
    required this.updateRelease,
    required this.currentVersion,
    required this.updateService,
  });

  /// Muestra el dialog de actualización
  /// Retorna true si el usuario inició la actualización, false si canceló
  static Future<bool> show(
    BuildContext context, {
    required UpdateRelease updateRelease,
    required String currentVersion,
    required UpdateService updateService,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      // Si es obligatoria, no se puede cerrar tocando fuera
      barrierDismissible: !updateRelease.force,
      builder: (context) => UpdateDialog(
        updateRelease: updateRelease,
        currentVersion: currentVersion,
        updateService: updateService,
      ),
    );
    return result ?? false;
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _errorMessage;

  Future<void> _startUpdate() async {
    setState(() {
      _isDownloading = true;
      _errorMessage = null;
    });

    try {
      // Escuchar el progreso de descarga
      await for (final progress in widget.updateService.downloadAndInstall(
        widget.updateRelease.downloadUrl,
      )) {
        if (mounted) {
          setState(() {
            _downloadProgress = progress;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _errorMessage = 'Error al descargar: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.rocket_launch,
              color: Colors.greenAccent,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Actualización Disponible',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Versiones
            _buildVersionRow(
              'Tu versión:',
              widget.currentVersion,
              Colors.white54,
            ),
            const SizedBox(height: 4),
            _buildVersionRow(
              'Nueva versión:',
              widget.updateRelease.version,
              Colors.greenAccent,
            ),
            const SizedBox(height: 16),

            // Changelog
            if (widget.updateRelease.changelog != null &&
                widget.updateRelease.changelog!.isNotEmpty) ...[
              const Text(
                'Novedades:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.updateRelease.changelog!,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Mensaje de seguridad sobre datos
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blueAccent.withValues(alpha: 0.2),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: Colors.blueAccent,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tus datos NO serán afectados',
                      style: TextStyle(color: Colors.blueAccent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            // Progress bar durante descarga
            if (_isDownloading) ...[
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Descargando... ${(_downloadProgress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _downloadProgress,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.greenAccent,
                    ),
                  ),
                ],
              ),
            ],

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        // Botón de cancelar (solo si no es obligatoria y no está descargando)
        if (!widget.updateRelease.force && !_isDownloading)
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Más tarde',
              style: TextStyle(color: Colors.white54),
            ),
          ),

        // Botón de actualizar
        ElevatedButton(
          onPressed: _isDownloading ? null : _startUpdate,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.greenAccent,
            foregroundColor: Colors.black,
            disabledBackgroundColor: Colors.greenAccent.withValues(alpha: 0.5),
          ),
          child: _isDownloading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              : const Text('Actualizar ahora'),
        ),
      ],
    );
  }

  Widget _buildVersionRow(String label, String version, Color versionColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        Text(
          'v$version',
          style: TextStyle(
            color: versionColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
