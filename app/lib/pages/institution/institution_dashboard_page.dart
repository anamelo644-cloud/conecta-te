// lib/pages/institution/institution_dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../models/conteudo_instituicao.dart';
import '../../services/notification_service.dart';
import '../../main.dart';
import '../notifications_page.dart';
import 'institution_guia_page.dart';
import 'institution_shell.dart';

class InstitutionDashboardPage extends StatefulWidget {
  const InstitutionDashboardPage({super.key});

  @override
  State<InstitutionDashboardPage> createState() => _InstitutionDashboardPageState();
}

class _InstitutionDashboardPageState extends State<InstitutionDashboardPage> with WidgetsBindingObserver {
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUnreadCount();
    // Registar callback para quando notificações são vistas via tap na notificação
    NotificationService.onNotificationsViewed = _loadUnreadCount;
  }

  @override
  void dispose() {
    if (NotificationService.onNotificationsViewed == _loadUnreadCount) {
      NotificationService.onNotificationsViewed = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadUnreadCount();
    }
  }

  Future<void> _loadUnreadCount() async {
    final count = await NotificationService().getUnreadCount();
    if (mounted) {
      setState(() => _unreadCount = count);
    }
  }

  Future<void> _openNotifications() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
    _loadUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Consumer<InstitutionProvider>(
          builder: (context, provider, _) {
            return Row(
              children: [
                const Text('Bem-vindo'),
                if (provider.currentInstitution != null) ...[
                  const Text(' | ', style: TextStyle(color: Colors.white70)),
                  Flexible(
                    child: Text(
                      provider.currentInstitution!.nome,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: _openNotifications,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                    if (_unreadCount > 0)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            _unreadCount > 9 ? '9+' : '$_unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<InstitutionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingConteudos && provider.conteudos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadConteudos(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // === GUIA ===
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const InstitutionGuiaPage()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Palette.green7.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.school, color: Palette.green7, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Como funciona?',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Palette.green7,
                                ),
                              ),
                              Text(
                                'Saiba como publicar conteúdos e alcançar a comunidade certa.',
                                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, size: 16, color: Palette.green7),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // === DASHBOARD - ESTATÍSTICAS ===
                _buildSectionTitle('DASHBOARD', Icons.dashboard),
                const SizedBox(height: 12),
                _buildStatsGrid(provider.estatisticas),
                const SizedBox(height: 24),

                // === MEUS CONTEÚDOS ===
                _buildSectionTitle('OS MEUS CONTEÚDOS', Icons.list_alt),
                const SizedBox(height: 12),
                if (provider.conteudos.isEmpty)
                  _buildEmptyState()
                else
                  ...provider.conteudos.take(3).map(
                        (conteudo) => _buildConteudoCard(context, conteudo),
                      ),
                if (provider.conteudos.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: TextButton(
                      onPressed: () {
                        // Navegar para tab "Meus" (index 2)
                        InstitutionShell.switchToTab(2);
                      },
                      child: Text(
                        'Ver todos (${provider.conteudos.length})',
                        style: const TextStyle(color: Palette.green7),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Palette.green7, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Palette.green7,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(EstatisticasInstituicao? stats) {
    final estatisticas = stats ?? EstatisticasInstituicao.empty();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildStatCard(
              icon: Icons.event,
              label: 'Eventos',
              value: estatisticas.eventos.toString(),
              color: Palette.green7,
              width: cardWidth,
            ),
            _buildStatCard(
              icon: Icons.volunteer_activism,
              label: 'Volunt.',
              value: estatisticas.voluntariados.toString(),
              color: Palette.green7,
              width: cardWidth,
            ),
            _buildStatCard(
              icon: Icons.assignment,
              label: 'Projetos',
              value: estatisticas.projetos.toString(),
              color: Palette.green7,
              width: cardWidth,
            ),
            _buildStatCard(
              icon: Icons.card_giftcard,
              label: 'Donativos',
              value: estatisticas.donativos.toString(),
              color: Palette.green7,
              width: cardWidth,
            ),
            _buildStatCard(
              icon: Icons.pending_actions,
              label: 'Pendentes',
              value: estatisticas.pendentes.toString(),
              color: Palette.green7,
              width: cardWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required double width,
  }) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          width: width,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark ? theme.cardColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.brightness == Brightness.dark ? Palette.darkSurfaceVariant : theme.colorScheme.surfaceContainerHighest),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green1,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Palette.green5, size: 30),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceSoft : Palette.green1,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add_circle_outline, size: 48, color: Palette.green7),
          ),
          const SizedBox(height: 16),
          Text(
            'Ainda não tem conteúdos',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Crie o seu primeiro evento, voluntariado, projeto ou donativo e comece a alcançar a comunidade.',
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                InstitutionShell.switchToTab(1);
              },
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Criar primeiro conteúdo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.green7,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConteudoCard(BuildContext context, ConteudoInstituicao conteudo) {
    Color statusColor;
    IconData statusIcon;

    switch (conteudo.status.toLowerCase()) {
      case 'aprovado':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'rejeitado':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
    }

    IconData tipoIcon;

    switch (conteudo.tipoConteudo.toLowerCase()) {
      case 'evento':
        tipoIcon = Icons.event;
        break;
      case 'voluntariado':
        tipoIcon = Icons.volunteer_activism;
        break;
      case 'donativo':
        tipoIcon = Icons.card_giftcard;
        break;
      default:
        tipoIcon = Icons.assignment;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green1,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(tipoIcon, color: Palette.green5, size: 24),
            ),
            title: Text(
              conteudo.nome,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Row(
              children: [
                Icon(statusIcon, size: 14, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  conteudo.statusLabel,
                  style: TextStyle(color: statusColor, fontSize: 12),
                ),
              ],
            ),
            trailing: Icon(statusIcon, color: statusColor),
          ),
          if (conteudo.isRejeitado && conteudo.mensagemAdmin != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.red.withOpacity(0.15)
                      : Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Motivo: ${conteudo.mensagemAdmin}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.red[300]
                      : Colors.red[700]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _showDeleteDialog(BuildContext context, ConteudoInstituicao conteudo) {
    final motivoController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar Conteúdo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tem a certeza que deseja eliminar "${conteudo.nome}"?'),
            const SizedBox(height: 16),
            TextField(
              controller: motivoController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Motivo da eliminação',
                hintText: 'Indique o motivo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = Provider.of<InstitutionProvider>(context, listen: false);
              final success = await provider.deleteConteudo(
                tipoConteudo: conteudo.tipoConteudo,
                conteudoId: conteudo.id,
                motivo: motivoController.text.trim(),
              );
              if (context.mounted && success) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dCtx) => Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Theme.of(context).brightness == Brightness.dark
                                ? Colors.red.withOpacity(0.15)
                                : Colors.red[50],
                            child: Icon(Icons.delete_forever, color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.red[300]
                                : Colors.red[700], size: 40),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Conteúdo eliminado com sucesso!',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'O conteúdo foi removido permanentemente.',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(dCtx),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.green7,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Entendido'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Wrapper para navegar com tipo pré-selecionado
class InstitutionCriarPageWrapper extends StatelessWidget {
  final String tipoInicial;

  const InstitutionCriarPageWrapper({super.key, required this.tipoInicial});

  @override
  Widget build(BuildContext context) {
    // Import dinâmico para evitar dependência circular
    return _CriarPagePlaceholder(tipoInicial: tipoInicial);
  }
}

class _CriarPagePlaceholder extends StatelessWidget {
  final String tipoInicial;

  const _CriarPagePlaceholder({required this.tipoInicial});

  @override
  Widget build(BuildContext context) {
    // Este será substituído pelo import real
    return Scaffold(
      appBar: AppBar(
        title: Text('Criar ${tipoInicial.substring(0, 1).toUpperCase()}${tipoInicial.substring(1)}'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text('Página de criar $tipoInicial'),
      ),
    );
  }
}
