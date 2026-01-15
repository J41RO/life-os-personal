import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MandatoryUpdateScreen extends StatelessWidget {
  final String appName;
  final VoidCallback? onUpdatePressed;

  const MandatoryUpdateScreen({
    super.key,
    this.appName = 'Life OS Finance',
    this.onUpdatePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false, // Block back button
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.system_update_alt,
                    size: 80, color: Colors.orange),
                const SizedBox(height: 24),
                Text(
                  'Actualización Requerida',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Existe una nueva versión crítica de la aplicación. Para continuar, debes actualizar.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: onUpdatePressed ??
                      () async {
                        final Uri url =
                            Uri.parse('https://mestocker.com/downloads');
                        if (!await launchUrl(url,
                            mode: LaunchMode.externalApplication)) {
                          debugPrint('Could not launch $url');
                        }
                      },
                  icon: const Icon(Icons.download),
                  label: const Text('Actualizar Ahora'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
