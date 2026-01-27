import 'package:flutter/material.dart';
import '../../core/services/sync_conflict_service.dart';

class ConflictDialog extends StatelessWidget {
  final String conflictDescription;

  const ConflictDialog({
    super.key,
    required this.conflictDescription,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Conflicto de Sincronización'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Se han detectado cambios en ambas versiones (local y nube). '
              'Debes elegir cuál conservar. La otra versión se perderá.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                conflictDescription,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(ConflictResolution.cancel),
          child: const Text('Cancelar'),
        ),
        FilledButton.tonal(
          onPressed: () =>
              Navigator.of(context).pop(ConflictResolution.useCloud),
          child: const Text('Usar Nube'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(ConflictResolution.useLocal),
          child: const Text('Usar Local'),
        ),
      ],
    );
  }
}
