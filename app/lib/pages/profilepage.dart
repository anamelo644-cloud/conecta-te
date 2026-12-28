// lib/pages/profile_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../providers/app_provider.dart';
import '../services/api_config.dart';
import 'login_page.dart';
import 'edit_profile_page.dart';
import 'notifications_settings_page.dart';
import 'terms_of_use_page.dart';
import 'privacy_policy_page.dart';
import 'about_us_page.dart';
import 'settings_privacy_page.dart';
import 'rewards_shop_page.dart';
import 'redemption_history_page.dart';
import 'help_faq_page.dart';
import 'onboarding_page.dart';
import 'sugestao_page.dart';
import 'reporte_page.dart';
import 'favoritos_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    // Refrescar perfil do servidor para atualizar pontos
    Future.microtask(() {
      context.read<AppProvider>().refreshProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<AppProvider>(
          builder: (context, provider, child) {
            final user = provider.currentUser;

            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.person_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Não autenticado'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      child: const Text('Fazer Login'),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // HEADER FLUTUANTE
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(vertical: 26),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green3,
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
                          // FOTO DE PERFIL
                          _buildProfilePhoto(user.fotoPerfil),
                          const SizedBox(height: 16),

                          // Nome
                          Text(
                            user.nome,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Email
                          Text(
                            user.email,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Tipo de conta
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 6),
                            decoration: BoxDecoration(
                              color: Palette.green7,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getTipoLabel(user.tipo),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          // Pontos (apenas para Ajudante e Híbrido)
                          if (user.tipo == 'ajudante' ||
                              user.tipo == 'hibrido') ...[
                            const SizedBox(height: 14),
                            _infoBox('Pontos', user.pontos.toString()),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // SECÇÃO: CONTA
                    _buildSectionTitle('Conta'),

                    _optionTile(
                      Icons.edit,
                      'Editar perfil',
                      subtitle: 'Nome, foto, morada, telefone',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfilePage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.notifications,
                      'Notificações',
                      subtitle: 'Gerir preferências de notificação',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsSettingsPage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.settings,
                      'Configurações e privacidade',
                      subtitle: 'Segurança, dados pessoais',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsPrivacyPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // SECÇÃO: FAVORITOS (apenas para Ajudante e Híbrido)
                    if (user.tipo == 'ajudante' || user.tipo == 'hibrido') ...[
                      _buildSectionTitle('Favoritos'),
                      _optionTile(
                        Icons.bookmark,
                        'Os Meus Favoritos',
                        subtitle: 'Conteúdos guardados',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FavoritosPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // SECÇÃO: RECOMPENSAS (apenas para Ajudante e Híbrido)
                    if (user.tipo == 'ajudante' || user.tipo == 'hibrido') ...[
                      _buildSectionTitle('Recompensas'),
                      _optionTile(
                        Icons.storefront,
                        'Loja de Recompensas',
                        subtitle: 'Trocar pontos por prémios',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RewardsShopPage(),
                            ),
                          );
                        },
                      ),
                      _optionTile(
                        Icons.history,
                        'Histórico de Resgates',
                        subtitle: 'Ver recompensas resgatadas',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RedemptionHistoryPage(),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 16),

                    // SECÇÃO: APOIE-NOS
                    _buildSectionTitle('Apoie-nos'),

                    _optionTile(
                      Icons.lightbulb,
                      'Sugerir Local',
                      subtitle: 'Ajuda-nos a chegar a mais locais',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SugestaoPage()),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.flag,
                      'Reportar Problema',
                      subtitle: 'Reportar erro ou conteúdo inapropriado',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ReportePage()),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.star,
                      'Avalie-nos',
                      subtitle: 'Deixe a sua opinião na Play Store',
                      onTap: () => _abrirPlayStore(context),
                    ),
                    _optionTile(
                      Icons.share,
                      'Partilhar App',
                      subtitle: 'Convide amigos para o Conecta-te',
                      onTap: () => _compartilharApp(context),
                    ),

                    const SizedBox(height: 16),

                    // SECÇÃO: INFORMAÇÕES
                    _buildSectionTitle('Informações'),

                    _optionTile(
                      Icons.play_circle,
                      'Como usar',
                      subtitle: 'Ver tutorial da aplicação',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const OnboardingPage(fromProfile: true),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.description,
                      'Termos de Uso',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TermsOfUsePage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.privacy_tip,
                      'Política de Privacidade',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyPage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.help,
                      'Ajuda e FAQ',
                      subtitle: 'Perguntas frequentes',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HelpFaqPage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.info,
                      'Sobre Nós',
                      subtitle: 'Conheça o Conecta-te',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AboutUsPage(),
                          ),
                        );
                      },
                    ),
                    _optionTile(
                      Icons.email,
                      'Contacte-nos',
                      subtitle: 'Enviar mensagem via email',
                      onTap: () => _openContactEmail(context),
                    ),

                    // Botao Admin
                    if (user.tipo == 'admin') ...[
                      const SizedBox(height: 16),
                      _buildSectionTitle('Administração'),
                      _optionTile(
                        Icons.admin_panel_settings,
                        'Painel de Administração',
                        subtitle: 'Gerir utilizadores e conteúdos',
                        color: Palette.green7,
                        onTap: () => _abrirPainelAdmin(context),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // SECÇÃO: SESSÃO
                    _optionTile(
                      Icons.logout,
                      'Terminar sessão',
                      color: Colors.red,
                      onTap: () => _handleLogout(context, provider),
                    ),

                    const SizedBox(height: 20),

                    // Versao da app
                    Center(
                      child: Text(
                        'Versão 1.0.0',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 12,
                        ),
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

  // Widget para titulo de seccao
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Palette.green7,
          ),
        ),
      ),
    );
  }

  // WIDGET PARA MOSTRAR FOTO DE PERFIL
  Widget _buildProfilePhoto(String? fotoUrl) {
    // Adicionar cache-busting para forçar recarregar a imagem quando atualizada
    final imageUrl = fotoUrl != null && fotoUrl.isNotEmpty
        ? (fotoUrl.contains('?')
            ? '$fotoUrl&t=${DateTime.now().millisecondsSinceEpoch}'
            : '$fotoUrl?t=${DateTime.now().millisecondsSinceEpoch}')
        : null;

    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: Palette.green7,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: imageUrl != null
            ? Image.network(
                imageUrl,
                key: ValueKey(fotoUrl),
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.person,
                      size: 56, color: Colors.white);
                },
              )
            : const Icon(Icons.person, size: 56, color: Colors.white),
      ),
    );
  }

  // Abrir email picker nativo para contacto
  Future<void> _openContactEmail(BuildContext context) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'conectate.suporte.pt@gmail.com',
      query: 'subject=Contacto - Conecta-te App',
    );

    try {
      // Tentar abrir diretamente sem verificar canLaunchUrl
      // porque canLaunchUrl pode retornar false mesmo quando funciona
      final launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nenhuma aplicação de email encontrada'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao abrir email: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _abrirPlayStore(BuildContext context) async {
    // Substitua pelo package name real da sua app
    const packageName = 'com.conectate.app';
    const url = 'https://play.google.com/store/apps/details?id=$packageName';

    try {
      final Uri uri = Uri.parse(url);
      final bool canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Tentar abrir a Play Store diretamente
        final marketUri = Uri.parse('market://details?id=$packageName');
        if (await canLaunchUrl(marketUri)) {
          await launchUrl(marketUri);
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível abrir a Play Store'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _compartilharApp(BuildContext context) async {
    try {
      await Share.share(
        'Descobre o Conecta-te! Uma app para voluntariado e solidariedade. '
        'Junta-te a nós e faz a diferença na tua comunidade!\n\n'
        'Descarrega aqui: https://play.google.com/store/apps/details?id=com.conectate.app',
        subject: 'Conecta-te - App de Voluntariado',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao partilhar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _abrirPainelAdmin(BuildContext context) async {
    final url = '${ApiConfig.baseUrl}/admin/admin_login.php';

    try {
      final Uri uri = Uri.parse(url);
      final bool canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível abrir o painel admin'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao abrir painel: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getTipoLabel(String tipo) {
    switch (tipo) {
      case 'ajudante':
        return 'Ajudante';
      case 'beneficiario':
        return 'Beneficiário';
      case 'hibrido':
        return 'Híbrido';
      case 'admin':
        return 'Admin';
      default:
        return tipo;
    }
  }

  Widget _infoBox(String title, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6)],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
        ],
      ),
    );
  }

  Widget _optionTile(
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 4)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  color != null ? color.withValues(alpha: 0.1) : Palette.green1,
              child: Icon(icon, color: color ?? Palette.green7),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: color ?? Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terminar Sessão'),
        content: const Text('Tens a certeza que queres sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.logout();
              if (!context.mounted) return;
              Navigator.of(ctx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text(
              'Sair',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
