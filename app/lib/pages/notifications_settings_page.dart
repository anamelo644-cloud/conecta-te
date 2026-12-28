// lib/pages/notifications_settings_page.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../services/notification_service.dart';

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  bool _notificacoesGerais = true;
  bool _notificacoesEventos = true;
  bool _notificacoesVoluntariado = true;
  bool _notificacoesProjetos = true;
  bool _notificacoesDonativos = true;
  bool _notificacoesRecompensas = true;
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
      _notificacoesGerais = prefs.getBool('notif_gerais') ?? true;
      _notificacoesEventos = prefs.getBool('notif_eventos') ?? true;
      _notificacoesVoluntariado = prefs.getBool('notif_voluntariado') ?? true;
      _notificacoesProjetos = prefs.getBool('notif_projetos') ?? true;
      _notificacoesDonativos = prefs.getBool('notif_donativos') ?? true;
      _notificacoesRecompensas = prefs.getBool('notif_recompensas') ?? true;

      _isLoading = false;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  /// Sincronizar toggle com tópico FCM e mostrar feedback
  Future<void> _toggleCategory(String key, String topic, bool value, String label) async {
    await _savePreference(key, value);

    try {
      if (value) {
        await _notifService.subscribeToTopic(topic);
      } else {
        await _notifService.unsubscribeFromTopic(topic);
      }
    } catch (e) {
      print('Erro ao alterar topico $topic: $e');
    }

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
                child: Text(
                  value
                      ? '$label ativadas'
                      : '$label desativadas',
                ),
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

  /// Desativar todas as notificações
  Future<void> _disableAll() async {
    setState(() {
      _notificacoesEventos = false;
      _notificacoesVoluntariado = false;
      _notificacoesProjetos = false;
      _notificacoesDonativos = false;
      _notificacoesRecompensas = false;
    });
    await _savePreference('notif_eventos', false);
    await _savePreference('notif_voluntariado', false);
    await _savePreference('notif_projetos', false);
    await _savePreference('notif_donativos', false);
    await _savePreference('notif_recompensas', false);

    try {
      await _notifService.unsubscribeFromTopic('all_users');
      await _notifService.unsubscribeFromTopic('voluntariados');
      await _notifService.unsubscribeFromTopic('donativos');
    } catch (e) {
      print('Erro ao desativar topicos: $e');
    }
  }

  /// Reativar tópico geral
  Future<void> _enableGeneral() async {
    try {
      await _notifService.subscribeToTopic('all_users');
    } catch (e) {
      print('Erro ao reativar topico geral: $e');
    }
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
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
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
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Notificações Gerais
                  _buildSectionTitle('Geral'),
                  _buildSwitchTile(
                    icon: Icons.notifications,
                    title: 'Notificações Gerais',
                    subtitle: 'Ativar ou desativar todas as notificações',
                    value: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesGerais = value);
                      _savePreference('notif_gerais', value);
                      if (!value) {
                        _disableAll();
                      } else {
                        _enableGeneral();
                      }
                      _toggleCategory('notif_gerais', 'all_users', value, 'Notificações');
                    },
                  ),

                  const SizedBox(height: 16),

                  // Notificações por Categoria
                  _buildSectionTitle('Por Categoria'),
                  _buildSwitchTile(
                    icon: Icons.event,
                    title: 'Eventos',
                    subtitle: 'Novos eventos e lembretes',
                    value: _notificacoesEventos && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesEventos = value);
                      _toggleCategory('notif_eventos', 'eventos', value, 'Notificações de eventos');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.volunteer_activism,
                    title: 'Voluntariado',
                    subtitle: 'Oportunidades de voluntariado',
                    value: _notificacoesVoluntariado && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesVoluntariado = value);
                      _toggleCategory('notif_voluntariado', 'voluntariados', value, 'Notificações de voluntariado');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.work,
                    title: 'Projetos',
                    subtitle: 'Atualizações de projetos',
                    value: _notificacoesProjetos && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesProjetos = value);
                      _toggleCategory('notif_projetos', 'projetos', value, 'Notificações de projetos');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.card_giftcard,
                    title: 'Donativos',
                    subtitle: 'Novos pedidos de donativos',
                    value: _notificacoesDonativos && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesDonativos = value);
                      _toggleCategory('notif_donativos', 'donativos', value, 'Notificações de donativos');
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.emoji_events,
                    title: 'Recompensas',
                    subtitle: 'Novas recompensas disponíveis',
                    value: _notificacoesRecompensas && _notificacoesGerais,
                    enabled: _notificacoesGerais,
                    onChanged: (value) {
                      setState(() => _notificacoesRecompensas = value);
                      _toggleCategory('notif_recompensas', 'recompensas', value, 'Notificações de recompensas');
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
        style: TextStyle(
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
          backgroundColor: enabled ? Palette.green1 : (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest),
          child: Icon(
            icon,
            color: enabled ? Palette.green7 : Colors.grey,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: enabled ? Theme.of(context).colorScheme.onSurface : Colors.grey,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: enabled ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6) : Colors.grey[400],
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
