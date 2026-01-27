import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OptionalUpdateDialog extends StatelessWidget {
  final VoidCallback onUpdatePressed;
  final VoidCallback onLaterPressed;
  final String version;

  const OptionalUpdateDialog({
    super.key,
    required this.onUpdatePressed,
    required this.onLaterPressed,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.new_releases, color: Colors.blue),
          SizedBox(width: 8),
          Text('Nueva Versión Disponible'),
        ],
      ),
      content: Text(
          'La versión $version está lista para descargar. ¿Quieres actualizar ahora?'),
      actions: [
        TextButton(
          onPressed: onLaterPressed,
          child: const Text('Más tarde'),
        ),
        FilledButton(
          onPressed: () async {
            final Uri url = Uri.parse('https://mestocker-web.vercel.app');
            if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
              debugPrint('Could not launch $url');
            }
          },
          child: const Text('Actualizar'),
        ),
      ],
    );
  }
}
