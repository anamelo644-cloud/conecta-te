import 'package:flutter/material.dart';
import 'package:conectateapp/main.dart';
import 'package:conectateapp/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

/// Botão flutuante de suporte por email
class SupportButton extends StatelessWidget {
  const SupportButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 16,
      child: FloatingActionButton(
        heroTag: 'support_email',
        backgroundColor: Palette.green7,
        tooltip: 'Suporte por email',
        onPressed: () => _abrirSuporte(context),
        child: const Icon(Icons.email, color: Colors.white),
      ),
    );
  }

  Future<void> _abrirSuporte(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.support_agent, color: Palette.green7),
            SizedBox(width: 12),
            Text('Suporte por email'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vai ser redirecionado para a aplicação de email.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Palette.darkSurfaceVariant : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16,
                              color: isDark ? Palette.darkTextSecondary : null),
                          const SizedBox(width: 8),
                          Text(
                            'Horário: Seg-Sex, 9h-18h',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Palette.darkTextSecondary : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.timer, size: 16,
                              color: isDark ? Palette.darkTextSecondary : null),
                          const SizedBox(width: 8),
                          Text(
                            'Resposta: Até 24h',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Palette.darkTextSecondary : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.email),
            label: const Text('Abrir email'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.green7,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      final uri = Uri(
        scheme: 'mailto',
        path: AppConstants.supportEmail,
        query: 'subject=${Uri.encodeComponent(AppConstants.supportEmailSubject)}',
      );

      var success = false;
      try {
        success = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('Erro ao abrir a aplicação de email: $e');
      }

      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Escreve-nos para ${AppConstants.supportEmail}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
