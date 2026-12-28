// lib/pages/redemption_history_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_provider.dart';
import '../services/recompensas_service.dart';

class RedemptionHistoryPage extends StatefulWidget {
  const RedemptionHistoryPage({super.key});

  @override
  State<RedemptionHistoryPage> createState() => _RedemptionHistoryPageState();
}

class _RedemptionHistoryPageState extends State<RedemptionHistoryPage> {
  List<Map<String, dynamic>> _redemptions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRedemptionHistory();
  }

  Future<void> _loadRedemptionHistory() async {
    final user = context.read<AppProvider>().currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await RecompensaService().getResgates(
        idUtilizador: user.id,
      );

      if (mounted) {
        setState(() {
          _redemptions = response.success && response.data != null
              ? response.data!
              : [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _redemptions = [];
          _isLoading = false;
        });
      }
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'ativo':
        return Colors.green;
      case 'utilizado':
        return Colors.grey;
      case 'concluido':
        return Colors.blue;
      case 'enviado':
        return Colors.orange;
      case 'pendente':
        return Colors.amber;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoLabel(String estado) {
    switch (estado) {
      case 'ativo':
        return 'Ativo';
      case 'utilizado':
        return 'Utilizado';
      case 'concluido':
        return 'Concluído';
      case 'enviado':
        return 'Enviado';
      case 'pendente':
        return 'Pendente';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'ativo':
        return Icons.check_circle;
      case 'utilizado':
        return Icons.done_all;
      case 'concluido':
        return Icons.volunteer_activism;
      case 'enviado':
        return Icons.local_shipping;
      case 'pendente':
        return Icons.hourglass_empty;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  void _showRedemptionDetails(BuildContext context, Map<String, dynamic> redemption) {
    final estado = redemption['estado'] as String? ?? 'pendente';
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getEstadoColor(estado).withValues(alpha: 0.1),
                  child: Icon(
                    _getEstadoIcon(estado),
                    color: _getEstadoColor(estado),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        redemption['nome'] ?? redemption['descricao'] ?? 'Recompensa',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _getEstadoLabel(estado),
                        style: TextStyle(
                          color: _getEstadoColor(estado),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildDetailRow('Data do Resgate', _formatDate(redemption['data_resgate'] ?? redemption['data'] ?? '')),
            _buildDetailRow('Pontos Utilizados', '${redemption['pontos_gastos'] ?? redemption['pontos'] ?? 0} pontos'),
            if (redemption['morada_envio'] != null)
              _buildDetailRow('Morada de Envio', redemption['morada_envio']),
            if (redemption['codigo'] != null)
              _buildDetailRow('Código', redemption['codigo']),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPontosGastos = _redemptions.fold<int>(
      0,
      (sum, r) => sum + ((r['pontos_gastos'] ?? r['pontos'] ?? 0) as int),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Resgates'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRedemptionHistory,
              child: Column(
                children: [
                  // Estatísticas
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Total de Resgates', '${_redemptions.length}'),
                        Container(
                          width: 1,
                          height: 40,
                          color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey[300],
                        ),
                        _buildStatItem('Pontos Utilizados', '$totalPontosGastos'),
                      ],
                    ),
                  ),

                  // Lista de resgates
                  Expanded(
                    child: _redemptions.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Icon(Icons.history, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Ainda não resgatou nenhuma recompensa',
                                style: TextStyle(color: Colors.grey[600]),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Visite a Loja de Recompensas para trocar os seus pontos',
                                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                            itemCount: _redemptions.length,
                            itemBuilder: (context, index) {
                              final redemption = _redemptions[index];
                              return _buildRedemptionCard(context, redemption);
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Palette.green7,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildRedemptionCard(BuildContext context, Map<String, dynamic> redemption) {
    final estado = redemption['estado'] as String? ?? 'pendente';
    final nome = redemption['nome'] ?? redemption['descricao'] ?? 'Recompensa';
    final pontos = redemption['pontos_gastos'] ?? redemption['pontos'] ?? 0;
    final data = redemption['data_resgate'] ?? redemption['data'] ?? '';

    return GestureDetector(
      onTap: () => _showRedemptionDetails(context, redemption),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getEstadoColor(estado).withValues(alpha: 0.1),
              child: Icon(
                _getEstadoIcon(estado),
                color: _getEstadoColor(estado),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, size: 14, color: Colors.amber[700]),
                      const SizedBox(width: 4),
                      Text(
                        '$pontos pontos',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.calendar_today, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(data),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getEstadoColor(estado).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getEstadoLabel(estado),
                style: TextStyle(
                  color: _getEstadoColor(estado),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
