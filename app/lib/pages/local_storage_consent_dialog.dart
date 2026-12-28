// lib/widgets/dialogs/local_storage_consent_dialog.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/constants.dart';

/// Diálogo de consentimento para armazenamento local
/// Aparece na primeira vez que o utilizador abre a app (após login)
/// Explica como a app guarda dados localmente
/// 
/// Uso:
/// ```dart
/// await LocalStorageConsentDialog.showIfNeeded(context);
/// ```
class LocalStorageConsentDialog {
  static const String _storageKey = 'storage_consent_shown';

  /// Mostra o diálogo apenas se ainda não foi mostrado antes
  static Future<void> showIfNeeded(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final bool alreadyShown = prefs.getBool(_storageKey) ?? false;

    if (!alreadyShown && context.mounted) {
      await show(context);
    }
  }

  /// Mostra o diálogo de armazenamento local
  static Future<void> show(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const _LocalStorageConsentDialogContent();
      },
    );
  }

  /// Marca o diálogo como já mostrado
  static Future<void> _markAsShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_storageKey, true);
  }

  /// Abre a política de privacidade
  static Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _LocalStorageConsentDialogContent extends StatelessWidget {
  const _LocalStorageConsentDialogContent();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 8,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ícone de topo
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cookie,
                size: 48,
                color: Color(AppConstants.primaryGreen),
              ),
            ),

            const SizedBox(height: 20),

            // Título
            const Text(
              'Armazenamento de Dados',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(AppConstants.darkGreen),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // Descrição principal
            Text(
              'Esta app guarda dados no seu dispositivo para:',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // Lista de funcionalidades
            _buildStorageItem(
              icon: Icons.login,
              text: 'Manter sessão iniciada',
            ),
            const SizedBox(height: 12),
            _buildStorageItem(
              icon: Icons.settings,
              text: 'Guardar preferências',
            ),
            const SizedBox(height: 12),
            _buildStorageItem(
              icon: Icons.cloud_off,
              text: 'Funcionar offline',
            ),

            const SizedBox(height: 24),

            // Informação sobre privacidade
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Não usamos cookies de publicidade ou rastreamento.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue.shade900,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Botões de ação
            Row(
              children: [
                // Botão "Saber Mais"
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await LocalStorageConsentDialog._openPrivacyPolicy();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(
                        color: Color(AppConstants.primaryGreen),
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Saber Mais',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(AppConstants.primaryGreen),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Botão "Aceitar"
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await LocalStorageConsentDialog._markAsShown();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(AppConstants.primaryGreen),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Aceitar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Nota sobre configuração futura
            Text(
              'Pode configurar isto depois nas definições',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageItem({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F3E8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(AppConstants.primaryGreen),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(AppConstants.darkGreen),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(
            Icons.check_circle,
            color: Color(AppConstants.primaryGreen),
            size: 20,
          ),
        ],
      ),
    );
  }
}