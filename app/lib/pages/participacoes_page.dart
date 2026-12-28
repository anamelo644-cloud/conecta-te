// lib/pages/participacoes_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import '../services/participacao_service.dart';
import '../models/participacao.dart';
// ignore: unused_import
import '../models/api_response.dart';

class ParticipacoesPage extends StatefulWidget {
  const ParticipacoesPage({super.key});

  @override
  _ParticipacoesPageState createState() => _ParticipacoesPageState();
}

class _ParticipacoesPageState extends State<ParticipacoesPage> {
  final _service = ParticipacaoService();
  List<Participacao> _participacoes = [];
  bool _isLoading = true;
  String? _error;
  String _filtroEstado = 'todas'; // 'todas', 'pendente', 'aprovada', 'rejeitada'

  Map<String, dynamic>? _estatisticas;

  @override
  void initState() {
    super.initState();
    _carregarParticipacoes();
  }

  Future<void> _carregarParticipacoes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final provider = Provider.of<AppProvider>(context, listen: false);
    final userId = provider.currentUser?.id;

    if (userId == null) {
      setState(() {
        _error = 'Utilizador não autenticado';
        _isLoading = false;
      });
      return;
    }

    final response = await _service.getMinhasParticipacoes(
      idUtilizador: userId,
      estado: _filtroEstado == 'todas' ? null : _filtroEstado,
    );

    if (response.success && response.data != null) {
      setState(() {
        _participacoes = response.data!.items;
        _estatisticas = response.data!.estatisticas;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = response.message;
        _isLoading = false;
      });
    }
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filtrar por estado',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildFiltroItem('Todas', 'todas'),
                _buildFiltroItem('Pendentes', 'pendente'),
                _buildFiltroItem('Aprovadas', 'aprovada'),
                _buildFiltroItem('Rejeitadas', 'rejeitada'),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFiltroItem(String label, String valor) {
    return RadioListTile<String>(
      value: valor,
      groupValue: _filtroEstado,
      onChanged: (value) {
        setState(() {
          _filtroEstado = value!;
        });
        Navigator.pop(context);
        _carregarParticipacoes();
      },
      title: Text(label),
      activeColor: Palette.green7,
    );
  }

  Color _getCorEstado(String estado) {
    switch (estado) {
      case 'pendente':
        return Colors.orange;
      case 'aprovada':
        return Colors.green;
      case 'rejeitada':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconEstado(String estado) {
    switch (estado) {
      case 'pendente':
        return Icons.pending;
      case 'aprovada':
        return Icons.check_circle;
      case 'rejeitada':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getTextoEstado(String estado) {
    switch (estado) {
      case 'pendente':
        return 'Em Análise';
      case 'aprovada':
        return 'Aprovada';
      case 'rejeitada':
        return 'Rejeitada';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('As Minhas Participações'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _mostrarFiltros,
            tooltip: 'Filtrar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Estatísticas
          if (_estatisticas != null) _buildEstatisticas(),

          // Lista
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _carregarParticipacoes,
                              child: const Text('Tentar Novamente'),
                            ),
                          ],
                        ),
                      )
                    : _participacoes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inbox, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                                const SizedBox(height: 16),
                                Text(
                                  'Ainda não submeteu participações',
                                  style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                                ),
                                
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _carregarParticipacoes,
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                              itemCount: _participacoes.length,
                              itemBuilder: (context, index) {
                                final part = _participacoes[index];
                                return _ParticipacaoCard(
                                  participacao: part,
                                  getCorEstado: _getCorEstado,
                                  getIconEstado: _getIconEstado,
                                  getTextoEstado: _getTextoEstado,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstatisticas() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Pendentes',
            (_estatisticas!['pendentes'] ?? 0).toString(),
            Colors.orange,
          ),
          _buildStatItem(
            'Aprovadas',
            (_estatisticas!['aprovadas'] ?? 0).toString(),
            Colors.green,
          ),
          _buildStatItem(
            'Pontos Ganhos',
            (_estatisticas!['total_pontos_ganhos'] ?? 0).toString(),
            Palette.green7,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        ),
      ],
    );
  }
}

class _ParticipacaoCard extends StatelessWidget {
  final Participacao participacao;
  final Color Function(String) getCorEstado;
  final IconData Function(String) getIconEstado;
  final String Function(String) getTextoEstado;

  const _ParticipacaoCard({
    required this.participacao,
    required this.getCorEstado,
    required this.getIconEstado,
    required this.getTextoEstado,
  });

  @override
  Widget build(BuildContext context) {
    final cor = getCorEstado(participacao.estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    participacao.nomeAtividade,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(getIconEstado(participacao.estado), size: 16, color: cor),
                      const SizedBox(width: 4),
                      Text(
                        getTextoEstado(participacao.estado),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: cor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Tipo: ${participacao.tipo == 'voluntariado' ? 'Voluntariado' : 'Projeto Social'}',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              'Data: ${participacao.dataParticipacaoFormatada ?? participacao.dataParticipacao}',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              participacao.descricaoAtividade,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  participacao.estado == 'rejeitada'
                      ? '0 pontos'
                      : '${participacao.pontosAtribuir} pontos',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: participacao.estado == 'rejeitada'
                        ? Colors.red
                        : Palette.green7,
                  ),
                ),
                Text(
                  'Submetido: ${participacao.dataSubmissaoFormatada ?? ''}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                ),
              ],
            ),
            if (participacao.observacoesAdmin != null) ...[
              const Divider(),
              Text(
                'Observações: ${participacao.observacoesAdmin}',
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}