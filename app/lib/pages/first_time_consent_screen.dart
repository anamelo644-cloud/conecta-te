// lib/pages/first_time_consent_screen.dart

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';

/// Tela de configurações iniciais no primeiro login
/// Design consistente com login_page e register_page
class FirstTimeConsentScreen extends StatefulWidget {
  const FirstTimeConsentScreen({super.key});

  @override
  State<FirstTimeConsentScreen> createState() => _FirstTimeConsentScreenState();
}

class _FirstTimeConsentScreenState extends State<FirstTimeConsentScreen> {
  bool _pushNotifications = true;
  bool _analytics = true;
  bool _locationPermission = true;
  static const String _privacyUrl =
      'https://anamelo644-cloud.github.io/conectate-legal/politica_privacidade.html';

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(_privacyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Palette.green7,
              Palette.green5,
              Palette.green3,
              Colors.white,
            ],
            stops: [0.0, 0.3, 0.6, 0.9],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Conteúdo scrollable
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // Ícone e título
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.settings_suggest,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Configurações Iniciais',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Personalize a sua experiência',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // Card principal branco
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Secção: Armazenamento de Dados
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Palette.green1,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.storage,
                                    color: Palette.green7,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Armazenamento de Dados',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Palette.green7,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            const Text(
                              'Esta app guarda dados localmente no seu dispositivo para:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 12),

                            _buildStorageItem(
                                Icons.login, 'Manter a sessão iniciada'),
                            _buildStorageItem(
                                Icons.settings, 'Guardar as suas preferências'),
                            _buildStorageItem(
                                Icons.cloud_off, 'Funcionar offline'),

                            const SizedBox(height: 16),

                            Container(
                              padding: const EdgeInsets.all(12),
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
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Não usamos cookies de publicidade ou rastreamento.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.blue.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Título preferências
                            const Text(
                              'Preferências Opcionais',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Palette.green7,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Pode alterar estas opções a qualquer momento nas definições',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Opções de consentimento - TÍTULOS SEM \n
                            _buildConsentOption(
                              icon: Icons.notifications_active,
                              iconColor: const Color(0xFFFF9800),
                              title: 'Notificações Push',
                              description:
                                  'Receba alertas sobre novos voluntariados, projetos e eventos',
                              value: _pushNotifications,
                              onChanged: (value) {
                                setState(() => _pushNotifications = value);
                              },
                              recommended: true,
                            ),

                            const SizedBox(height: 12),

                            _buildConsentOption(
                              icon: Icons.analytics,
                              iconColor: const Color(0xFF2196F3),
                              title: 'Análise de Uso',
                              description:
                                  'Ajude-nos a melhorar a app com dados anónimos',
                              value: _analytics,
                              onChanged: (value) {
                                setState(() => _analytics = value);
                              },
                              recommended: true,
                            ),

                            const SizedBox(height: 12),

                            _buildConsentOption(
                              icon: Icons.location_on,
                              iconColor: const Color(0xFF4CAF50),
                              title: 'Localização',
                              description:
                                  'Mostre conteúdos e voluntariados perto de si no mapa',
                              value: _locationPermission,
                              onChanged: (value) {
                                setState(() => _locationPermission = value);
                              },
                              recommended: true,
                            ),

                            const SizedBox(height: 20),

                            // Link privacidade
                            Center(
                              child: TextButton.icon(
                                onPressed: _openPrivacyPolicy,
                                icon: const Icon(
                                  Icons.privacy_tip_outlined,
                                  size: 18,
                                  color: Palette.green7,
                                ),
                                label: const Text(
                                  'Ver Política de Privacidade',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Palette.green7,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Botão Continuar fixo
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_locationPermission) {
                          final status = await Geolocator.checkPermission();
                          if (status == LocationPermission.denied ||
                              status == LocationPermission.deniedForever) {
                            await Geolocator.requestPermission();
                          }
                        }
                        if (!mounted) return;
                        Navigator.pop(context, {
                          'pushNotifications': _pushNotifications,
                          'analytics': _analytics,
                          'locationPermission': _locationPermission,
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Palette.green7,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Continuar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorageItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Palette.green7,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          const Icon(
            Icons.check_circle,
            size: 18,
            color: Palette.green7,
          ),
        ],
      ),
    );
  }

  Widget _buildConsentOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool recommended = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Palette.green1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? Palette.green7 : Colors.grey.shade300,
          width: value ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Título e badge agora em Column ao invés de Row
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Palette.green7,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Recomendado',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeColor: Palette.green7,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
