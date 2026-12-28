// lib/pages/about_us_page.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre Nós'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          children: [
            // Header com logo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: Theme.of(context).brightness == Brightness.dark
                      ? [Palette.darkBackground, Palette.darkSurface]
                      : [Palette.green3, Palette.green1],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Palette.green7,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.favorite,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Conecta-te',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Versão 1.0.0',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Missão
                  _buildInfoCard(
                    context: context,
                    icon: Icons.flag,
                    title: 'A Nossa Missão',
                    content:
                        'Conectar pessoas na área metropolitana do porto que querem fazer a diferença com organizações '
                        'e projetos sociais que precisam de apoio. Acreditamos que juntos podemos '
                        'construir uma sociedade mais solidária e inclusiva.',
                  ),

                  const SizedBox(height: 16),

                  // Visão
                  _buildInfoCard(
                    context: context,
                    icon: Icons.visibility,
                    title: 'A Nossa Visão',
                    content:
                        'Ser a principal plataforma de voluntariado em Portugal, '
                        'facilitando milhares de conexões entre voluntários e causas sociais, '
                        'promovendo o impacto positivo na comunidade.',
                  ),

                  const SizedBox(height: 16),

                  // Valores
                  _buildInfoCard(
                    context: context,
                    icon: Icons.favorite,
                    title: 'Os Nossos Valores',
                    content:
                        'Solidariedade - Acreditamos no poder da ajuda mútua\n\n'
                        'Transparência - Atuamos com honestidade e clareza\n\n'
                        'Inclusão - Acolhemos todas as pessoas\n\n'
                        'Impacto - Focamo-nos em resultados concretos',
                  ),

                  const SizedBox(height: 24),

                  // Redes Sociais
                  Text(
                    'Siga-nos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Palette.green7,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSocialButton(
                        context,
                        Icons.facebook,
                        'Facebook',
                        () => _launchUrl('https://www.facebook.com/share/1E1TodJ1SX/'),
                      ),
                      const SizedBox(width: 16),
                      _buildSocialButton(
                        context,
                        Icons.camera_alt,
                        'Instagram',
                        () => _launchUrl('https://www.instagram.com/conecta_te_pt?igsh=bXd2enN2N2IyMjhs'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Créditos
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Desenvolvido com',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.favorite,
                                color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'em Portugal',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '2025 Conecta-te. Todos os direitos reservados.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green1,
                child: Icon(icon, color: Palette.green7, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green1,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Palette.green7, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Palette.green7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
