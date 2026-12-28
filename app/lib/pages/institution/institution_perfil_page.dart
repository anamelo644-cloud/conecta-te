// lib/pages/institution/institution_perfil_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/institution_provider.dart';
import '../../main.dart';
import '../login_page.dart';
import '../terms_of_use_page.dart';
import '../privacy_policy_page.dart';
import 'institution_help_faq_page.dart';
import '../about_us_page.dart';
import '../reporte_page.dart';
import 'institution_edit_profile_page.dart';
import 'institution_onboarding_page.dart';
import 'institution_settings_privacy_page.dart';
import 'institution_notifications_settings_page.dart';

class InstitutionPerfilPage extends StatelessWidget {
  const InstitutionPerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Consumer<InstitutionProvider>(
        builder: (context, provider, _) {
          final institution = provider.currentInstitution;

          if (institution == null) {
            return const Center(child: Text('Nenhuma instituição logada'));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

              // === HEADER CARD (estilo user profile) ===
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(vertical: 26),
                decoration: BoxDecoration(
                  color: isDark ? Palette.darkSurface : Palette.green3,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Logo
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: Palette.green1,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: institution.logo != null && institution.logo!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.network(
                                institution.logo!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.business,
                                  size: 40,
                                  color: Palette.green7,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.business,
                              size: 40,
                              color: Palette.green7,
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Nome
                    Text(
                      institution.nome,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),

                    // Email
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.email_outlined, size: 14,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                        const SizedBox(width: 4),
                        Text(
                          institution.email,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    // Telefone
                    if (institution.telefone != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone_outlined, size: 14,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                          const SizedBox(width: 4),
                          Text(
                            institution.telefone!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Badge tipo instituição
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(
                        color: Palette.green7,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        institution.tipoInstituicaoFormatado,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === INFORMAÇÕES ===
              _buildSectionTitle('INFORMAÇÕES'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(context, 'Tipo', institution.tipoInstituicaoFormatado),
                    const Divider(),
                    _buildInfoRow(
                      context,
                      'Áreas',
                      institution.areasAtuacao.isNotEmpty
                          ? institution.areasAtuacao.join(', ')
                          : 'Não definidas',
                    ),
                    if (institution.nif != null && institution.nif!.isNotEmpty) ...[
                      const Divider(),
                      _buildInfoRow(context, 'NIF', institution.nif!),
                    ],
                    if (institution.morada != null && institution.morada!.isNotEmpty) ...[
                      const Divider(),
                      _buildInfoRow(context, 'Morada', institution.morada!),
                    ],
                    if (institution.website != null && institution.website!.isNotEmpty) ...[
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 100,
                              child: Text(
                                'Website',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  String url = institution.website!;
                                  if (!url.startsWith('http://') && !url.startsWith('https://')) {
                                    url = 'https://$url';
                                  }
                                  final uri = Uri.parse(url);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  }
                                },
                                child: Text(
                                  institution.website!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === ESTATÍSTICAS ===
              _buildSectionTitle('ESTATÍSTICAS'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildStatRow(
                      context,
                      'Total de conteúdos',
                      provider.estatisticas?.total.toString() ?? '0',
                      Icons.folder,
                    ),
                    const Divider(),
                    _buildStatRow(
                      context,
                      'Aprovados',
                      provider.estatisticas?.aprovados.toString() ?? '0',
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                    const Divider(),
                    _buildStatRow(
                      context,
                      'Pendentes',
                      provider.estatisticas?.pendentes.toString() ?? '0',
                      Icons.pending,
                      color: Colors.orange,
                    ),
                    const Divider(),
                    _buildStatRow(
                      context,
                      'Rejeitados',
                      provider.estatisticas?.rejeitados.toString() ?? '0',
                      Icons.cancel,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === RESPONSÁVEL ===
              _buildSectionTitle('RESPONSÁVEL'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(context, 'Nome', institution.nomeResponsavel),
                    if (institution.emailResponsavel != null) ...[
                      const Divider(),
                      _buildInfoRow(context, 'Email', institution.emailResponsavel!),
                    ],
                    if (institution.telefoneResponsavel != null) ...[
                      const Divider(),
                      _buildInfoRow(context, 'Telefone', institution.telefoneResponsavel!),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // === CONTA ===
              _buildSectionTitle('CONTA'),
              const SizedBox(height: 12),
              _buildInfoTile(
                context,
                icon: Icons.edit,
                title: 'Editar Dados',
                subtitle: 'Alterar informações da instituição',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InstitutionEditProfilePage(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.security,
                title: 'Configurações e Privacidade',
                subtitle: 'Segurança, privacidade e dados',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InstitutionSettingsPrivacyPage(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.notifications,
                title: 'Notificações',
                subtitle: 'Gerir alertas de participações e conteúdos',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InstitutionNotificationsSettingsPage(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // === INFORMAÇÕES ===
              _buildSectionTitle('INFORMAÇÕES'),
              const SizedBox(height: 12),
              _buildInfoTile(
                context,
                icon: Icons.description,
                title: 'Termos de Uso',
                subtitle: 'Consultar os termos e condições',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TermsOfUsePage()),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.privacy_tip,
                title: 'Política de Privacidade',
                subtitle: 'Como tratamos os seus dados',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.help,
                title: 'Ajuda e FAQ',
                subtitle: 'Perguntas frequentes',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InstitutionHelpFaqPage()),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.info,
                title: 'Sobre Nós',
                subtitle: 'Conheça o Conecta-te',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutUsPage()),
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.email,
                title: 'Contacte-nos',
                subtitle: 'Enviar mensagem via email',
                onTap: () async {
                  final Uri emailUri = Uri(
                    scheme: 'mailto',
                    path: 'conectate.suporte.pt@gmail.com',
                    query: 'subject=Contacto - Conecta-te (Instituição)',
                  );
                  if (await canLaunchUrl(emailUri)) {
                    await launchUrl(emailUri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.flag,
                title: 'Reportar Problema',
                subtitle: 'Reportar erro ou conteúdo inapropriado',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportePage(isInstitution: true),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // === COMO FUNCIONA ===
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Palette.green1,
                    child: Icon(Icons.menu_book, color: Palette.green7),
                  ),
                  title: const Text(
                    'Como Funciona',
                    style: TextStyle(
                      color: Palette.green7,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    'Rever a introdução e guia da plataforma',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InstitutionOnboardingPage(fromProfile: true),
                      ),
                    );
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // === APOIE-NOS ===
              _buildSectionTitle('APOIE-NOS'),
              const SizedBox(height: 12),
              _buildInfoTile(
                context,
                icon: Icons.star_rate,
                title: 'Avalie-nos',
                subtitle: 'Deixe a sua avaliação na loja de apps',
                onTap: () => _rateApp(),
              ),
              const SizedBox(height: 8),
              _buildInfoTile(
                context,
                icon: Icons.share,
                title: 'Partilhar App',
                subtitle: 'Partilhe o Conecta-te com amigos',
                onTap: () => _shareApp(),
              ),
              const SizedBox(height: 24),

              // === BOTÃO LOGOUT ===
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.red.withOpacity(0.15) : Colors.red[50],
                    child: const Icon(Icons.logout, color: Colors.red),
                  ),
                  title: const Text(
                    'Terminar Sessão',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    'Sair da conta da instituição',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                  onTap: () => _showLogoutDialog(context, provider),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Versão 1.0.0',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
                ),
              ),
              const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Palette.green8,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Palette.green1,
          child: Icon(icon, color: Palette.green7),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Palette.green7,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color ?? Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  void _rateApp() {
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.conectate.app',
    );
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _shareApp() {
    Share.share(
      'Descobre o Conecta-te – a app que liga voluntários a instituições! '
      'https://play.google.com/store/apps/details?id=com.conectate.app',
      subject: 'Conecta-te App',
    );
  }

  void _showLogoutDialog(BuildContext context, InstitutionProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text('Terminar Sessão'),
          ],
        ),
        content: const Text('Tem a certeza que deseja sair da sua conta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
              provider.logout();
            },
            child: const Text('Sair', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
