// lib/pages/notifications_page.dart
// Página de histórico de notificações recebidas

import 'package:flutter/material.dart';
import '../main.dart';
import '../services/notification_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final history = await NotificationService().getNotificationHistory();
    await NotificationService().markAllAsRead();

    if (mounted) {
      setState(() {
        _notifications = history;
        _isLoading = false;
      });
    }
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpar Histórico'),
        content: const Text('Tens a certeza que queres apagar todas as notificações?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Limpar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await NotificationService().clearHistory();
      if (mounted) {
        setState(() => _notifications = []);
      }
    }
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) return 'Agora';
      if (diff.inMinutes < 60) return 'Há ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'Há ${diff.inHours}h';
      if (diff.inDays < 7) return 'Há ${diff.inDays} dias';

      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return '';
    }
  }

  IconData _getNotificationIcon(Map<String, dynamic> data) {
    final type = data['type'] as String? ?? '';
    switch (type) {
      case 'novo_voluntariado':
        return Icons.volunteer_activism;
      case 'novo_evento':
        return Icons.event;
      case 'novo_projeto':
        return Icons.work;
      case 'participacao_aprovada':
        return Icons.check_circle;
      case 'participacao_rejeitada':
        return Icons.cancel;
      case 'novo_donativo':
        return Icons.card_giftcard;
      case 'recompensa':
        return Icons.emoji_events;
      case 'conteudo_aprovado':
      case 'instituicao_aprovada':
        return Icons.check_circle;
      case 'conteudo_rejeitado':
      case 'instituicao_rejeitada':
        return Icons.cancel;
      case 'conteudo_atualizado':
        return Icons.update;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(Map<String, dynamic> data) {
    final type = data['type'] as String? ?? '';
    switch (type) {
      case 'participacao_aprovada':
      case 'conteudo_aprovado':
      case 'instituicao_aprovada':
        return Palette.green7;
      case 'participacao_rejeitada':
      case 'conteudo_rejeitado':
      case 'instituicao_rejeitada':
        return Colors.red;
      case 'conteudo_atualizado':
        return Colors.blue;
      default:
        return Palette.green7;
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
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Limpar histórico',
              onPressed: _clearHistory,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  color: Palette.green7,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(0, 8, 0, 8 + MediaQuery.of(context).padding.bottom),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
                      indent: 72,
                    ),
                    itemBuilder: (context, index) {
                      final notif = _notifications[index];
                      final data = notif['data'] as Map<String, dynamic>? ?? {};
                      final isRead = notif['read'] == true;

                      return Container(
                        color: isRead ? null : Palette.green1.withValues(alpha: 0.3),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: _getNotificationColor(data).withValues(alpha: 0.15),
                            child: Icon(
                              _getNotificationIcon(data),
                              color: _getNotificationColor(data),
                              size: 22,
                            ),
                          ),
                          title: Text(
                            notif['title'] ?? 'Notificação',
                            style: TextStyle(
                              fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (notif['body'] != null && notif['body'].toString().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  notif['body'],
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                _formatTimestamp(notif['timestamp']),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Palette.green1,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.notifications_none,
              size: 50,
              color: Palette.green7,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Sem notificações',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'As tuas notificações aparecerão aqui',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}
