import 'package:flutter/material.dart';
import '../../domain/entities/update_release.dart';
import '../../data/services/update_service.dart';
import '../../presentation/widgets/update_dialog.dart';

/// Indicador sutil de actualización disponible
/// - Gris claro cuando no hay actualización
/// - Azul tecnológico con pulso cuando hay actualización disponible
class UpdateIndicator extends StatefulWidget {
  final UpdateService updateService;
  final VoidCallback? onTap;

  const UpdateIndicator({super.key, required this.updateService, this.onTap});

  @override
  State<UpdateIndicator> createState() => _UpdateIndicatorState();
}

class _UpdateIndicatorState extends State<UpdateIndicator>
    with SingleTickerProviderStateMixin {
  // Estado de actualización
  UpdateRelease? _updateRelease;
  String? _currentVersion;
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
      } else if (status == AnimationStatus.dismissed &&
          _updateRelease != null) {
        // Esperar 5 segundos antes de volver a pulsar
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted && _updateRelease != null) {
            _pulseController.forward();
          }
        });
      }
    });
  }

  /// Verifica si hay actualizaciones disponibles
  Future<void> _checkForUpdates() async {
    try {
      final updateRelease = await widget.updateService.checkForUpdates();
      final currentVersion = await widget.updateService.getCurrentVersion();

      if (mounted) {
        setState(() {
          _updateRelease = updateRelease;
          _currentVersion = currentVersion;
          _isChecking = false;
        });

        // Iniciar animación de pulso si hay actualización
        if (updateRelease != null) {
          _pulseController.forward();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _updateRelease = null;
          _currentVersion = null;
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
    if (_updateRelease == null || _currentVersion == null) return;

    UpdateDialog.show(
      context,
      updateRelease: _updateRelease!,
      currentVersion: _currentVersion!,
      updateService: widget.updateService,
    ).then((updated) {
      if (updated) {
        // Maybe handle post-update UI if needed, usually app closes.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasUpdate = _updateRelease != null;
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
                ? 'Actualización disponible: v${_updateRelease!.version}'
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
