import 'package:flutter/material.dart';
import '../../data/services/update_service.dart';

/// Indicador sutil de actualización disponible
/// - Gris claro cuando no hay actualización
/// - Azul tecnológico con pulso cuando hay actualización disponible
class UpdateIndicator extends StatefulWidget {
  final UpdateService updateService;
  final VoidCallback? onTap;

  const UpdateIndicator({
    super.key,
    required this.updateService,
    this.onTap,
  });

  @override
  State<UpdateIndicator> createState() => _UpdateIndicatorState();
}

class _UpdateIndicatorState extends State<UpdateIndicator>
    with SingleTickerProviderStateMixin {
  // Estado de actualización
  UpdateInfo? _updateInfo;
  bool _isChecking = true;

  // Animación de pulso
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Color azul tecnológico para cuando hay actualización
  static const Color _activeColor = Color(0xFF00B4D8);
  // Color gris claro para cuando no hay actualización
  static const Color _inactiveColor = Color(0xFF4A4A4A);

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _checkForUpdates();
  }

  /// Inicializa la animación de pulso
  void _initAnimation() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Repetir la animación cada 5 segundos si hay actualización
    _pulseController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _pulseController.reverse();
      } else if (status == AnimationStatus.dismissed && _updateInfo != null) {
        // Esperar 5 segundos antes de volver a pulsar
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted && _updateInfo != null) {
            _pulseController.forward();
          }
        });
      }
    });
  }

  /// Verifica si hay actualizaciones disponibles
  Future<void> _checkForUpdates() async {
    try {
      final updateInfo = await widget.updateService.checkForUpdates();
      if (mounted) {
        setState(() {
          _updateInfo = updateInfo;
          _isChecking = false;
        });

        // Iniciar animación de pulso si hay actualización
        if (updateInfo != null) {
          _pulseController.forward();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _updateInfo = null;
          _isChecking = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  /// Muestra el dialog con detalles de la actualización
  void _showUpdateDetails() {
    if (_updateInfo == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _activeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.system_update,
                color: _activeColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Nueva Versión',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Versiones
            _buildVersionRow('Tu versión:', _updateInfo!.currentVersion),
            const SizedBox(height: 4),
            _buildVersionRow('Nueva versión:', _updateInfo!.newVersion, isNew: true),
            const SizedBox(height: 16),

            // Changelog
            if (_updateInfo!.changelog.isNotEmpty) ...[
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
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _updateInfo!.changelog,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Más tarde',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onTap?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _activeColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionRow(String label, String version, {bool isNew = false}) {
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
            color: isNew ? _activeColor : Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasUpdate = _updateInfo != null;
    final Color color = hasUpdate ? _activeColor : _inactiveColor;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: hasUpdate ? _pulseAnimation.value : 1.0,
          child: Tooltip(
            message: _isChecking
                ? 'Verificando actualizaciones...'
                : hasUpdate
                    ? 'Actualización disponible: v${_updateInfo!.newVersion}'
                    : 'Sin actualizaciones',
            child: InkWell(
              onTap: hasUpdate ? _showUpdateDetails : null,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: hasUpdate ? 0.15 : 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.withValues(alpha: hasUpdate ? 0.5 : 0.1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isChecking
                          ? Icons.sync
                          : hasUpdate
                              ? Icons.system_update
                              : Icons.check_circle_outline,
                      size: 14,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isChecking
                          ? '...'
                          : hasUpdate
                              ? 'Update'
                              : 'Al día',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
