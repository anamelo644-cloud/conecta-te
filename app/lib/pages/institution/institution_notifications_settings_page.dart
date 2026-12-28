import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../../services/notification_service.dart';

class InstitutionNotificationsSettingsPage extends StatefulWidget {
  const InstitutionNotificationsSettingsPage({super.key});

  @override
  State<InstitutionNotificationsSettingsPage> createState() =>
      _InstitutionNotificationsSettingsPageState();
}

class _InstitutionNotificationsSettingsPageState
    extends State<InstitutionNotificationsSettingsPage> {
  bool _notificacoesGerais = true;
  bool _notificacoesParticipacoes = true;
  bool _notificacoesAprovacoes = true;
  bool _notificacoesPlataforma = true;
  bool _isLoading = true;

  final NotificationService _notifService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificacoesGerais = prefs.getBool('inst_notif_gerais') ?? true;
      _notificacoesParticipacoes = prefs.getBool('inst_notif_participacoes') ?? true;
      _notificacoesAprovacoes = prefs.getBool('inst_notif_aprovacoes') ?? true;
      _notificacoesPlataforma = prefs.getBool('inst_notif_plataforma') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _toggleCategory(
      String key, String topic, bool value, String label) async {
    await _savePreference(key, value);
    try {
      if (value) {
        await _notifService.subscribeToTopic(topic);
      } else {
        await _notifService.unsubscribeFromTopic(topic);
      }
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                value ? Icons.notifications_active : Icons.notifications_off,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(value ? '$label ativadas' : '$label desativadas'),
              ),
            ],
          ),
          backgroundColor: value ? Palette.green7 : Colors.grey[700],
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _disableAll() async {
    setState(() {
      _notificacoesParticipacoes = false;
      _notificacoesAprovacoes = false;
      _notificacoesPlataforma = false;
    });
    await _savePreference('inst_notif_participacoes', false);
    await _savePreference('inst_notif_aprovacoes', false);
    await _savePreference('inst_notif_plataforma', false);
    try {
      await _notifService.unsubscribeFromTopic('inst_participacoes');
      await _notifService.unsubscribeFromTopic('inst_aprovacoes');
      await _notifService.unsubscribeFromTopic('inst_plataforma');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Palette.darkSurface
                        : Palette.green1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.notifications_active,
                          size: 40,
                          color: Palette.green7,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gerir Notificações',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Escolha que notificações pretende receber',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildSectionTitle('Geral'),
                  _buildSwitchTile(
                    icon: Icons.notifications,
                    title: 'Notificações Gerais',
                    subtitle: 'Ativar ou desativar todas as notificações',
                    value: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesGerais = value);
                      _savePreference('inst_notif_gerais', value);
                      if (!value) _disableAll();
                      _toggleCategory(
                          'inst_notif_gerais', 'inst_geral', value, 'Notificações');
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildSectionTitle('Por Categoria'),
                  _buildSwitchTile(
                    icon: Icons.assignment_turned_in,
                    title: 'Novas Participações',
                    subtitle: 'Quando alguém submete uma participação',
                    value: _notificacoesParticipacoes && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesParticipacoes = value);
                      _toggleCategory('inst_notif_participacoes',
                          'inst_participacoes', value, 'Notificações de participações');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.check_circle_outline,
                    title: 'Aprovações de Conteúdo',
                    subtitle: 'Quando os seus conteúdos são aprovados ou rejeitados',
                    value: _notificacoesAprovacoes && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesAprovacoes = value);
                      _toggleCategory('inst_notif_aprovacoes', 'inst_aprovacoes',
                          value, 'Notificações de aprovações');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.campaign,
                    title: 'Atualizações da Plataforma',
                    subtitle: 'Novidades e comunicados do Conecta-te',
                    value: _notificacoesPlataforma && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesPlataforma = value);
                      _toggleCategory('inst_notif_plataforma', 'inst_plataforma',
                          value, 'Notificações da plataforma');
                    },
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Palette.green7,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        secondary: CircleAvatar(
          backgroundColor: enabled
              ? Palette.green1
              : (Theme.of(context).brightness == Brightness.dark
                  ? Palette.darkSurfaceVariant
                  : Theme.of(context).colorScheme.surfaceContainerHighest),
          child: Icon(
            icon,
            color: enabled ? Palette.green7 : Colors.grey,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: enabled
                ? Theme.of(context).colorScheme.onSurface
                : Colors.grey,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: enabled
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                : Colors.grey[400],
          ),
        ),
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: Palette.green7,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
