// lib/pages/institution/institution_participacoes_page.dart
// Página de gestão de participações submetidas nos conteúdos da instituição

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../main.dart';
import '../../services/api_config.dart';
import '../../services/institution_service.dart';

class InstitutionParticipacoesPage extends StatefulWidget {
  const InstitutionParticipacoesPage({super.key});

  @override
  State<InstitutionParticipacoesPage> createState() =>
      _InstitutionParticipacoesPageState();
}

class _InstitutionParticipacoesPageState
    extends State<InstitutionParticipacoesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> _participacoes = [];
  Map<String, int> _stats = {
    'total': 0,
    'pendentes': 0,
    'aprovadas': 0,
    'rejeitadas': 0,
  };

  bool _isLoading = true;
  String _filtroAtual = 'todas';

  final List<_TabInfo> _tabs = const [
    _TabInfo('Pendentes',  'pendente',  Icons.hourglass_top,    Colors.orange),
    _TabInfo('Aprovadas',  'aprovada',  Icons.check_circle,     Colors.green),
    _TabInfo('Rejeitadas', 'rejeitada', Icons.cancel,           Colors.red),
    _TabInfo('Todas',      'todas',     Icons.list_alt,         Palette.green7),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _filtroAtual = _tabs[_tabController.index].filtro;
        _loadParticipacoes();
      }
    });
    _loadParticipacoes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadParticipacoes() async {
    setState(() => _isLoading = true);

    final token = InstitutionService().authToken;
    if (token == null) return;

    try {
      final uri = Uri.parse(
        '${ApiConfig.institutionGetParticipacoes}?status=$_filtroAtual',
      );
      final resp = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 20));

      if (!mounted) return;

      final body = jsonDecode(resp.body);
      if (body['success'] == true) {
        final data = body['data'] as Map<String, dynamic>;
        final est = data['estatisticas'] as Map<String, dynamic>? ?? {};
        setState(() {
          _participacoes = List<Map<String, dynamic>>.from(
              data['participacoes'] as List);
          _stats = {
            'total':      (est['total']      as num?)?.toInt() ?? 0,
            'pendentes':  (est['pendentes']  as num?)?.toInt() ?? 0,
            'aprovadas':  (est['aprovadas']  as num?)?.toInt() ?? 0,
            'rejeitadas': (est['rejeitadas'] as num?)?.toInt() ?? 0,
          };
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _validar(
      Map<String, dynamic> participacao, String acao) async {
    // Pedir motivo se rejeitar
    String? observacoes;
    if (acao == 'rejeitar') {
      observacoes = await _pedirMotivo();
      if (observacoes == null) return; // cancelou
    }

    final token = InstitutionService().authToken;
    if (token == null) return;

    try {
      final resp = await http
          .post(
            Uri.parse(ApiConfig.institutionValidarParticipacao),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'participacao_id': participacao['id'],
              'acao': acao,
              if (observacoes != null) 'observacoes': observacoes,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      final body = jsonDecode(resp.body);
      final msg = body['message'] as String? ?? '';

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor:
            body['success'] == true ? Palette.green7 : Colors.red,
      ));

      if (body['success'] == true) _loadParticipacoes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erro: $e'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<String?> _pedirMotivo() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Motivo da Rejeição'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Explique o motivo (opcional)...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rejeitar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _verDetalhes(Map<String, dynamic> p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ParticipacaoDetalhesSheet(
        participacao: p,
        onValidar: _validar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Participações'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: false,
          tabs: _tabs.map((t) {
            final count = _stats[t.filtro == 'todas' ? 'total' : '${t.filtro}s'] ?? 0;
            return Tab(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(t.label, style: const TextStyle(fontSize: 11)),
                  if (count > 0)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((_) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_participacoes.isEmpty) {
            return _buildEmpty();
          }
          return RefreshIndicator(
            onRefresh: _loadParticipacoes,
            color: Palette.green7,
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                  0, 8, 0, 8 + MediaQuery.of(context).padding.bottom),
              itemCount: _participacoes.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: isDark
                    ? Palette.darkSurfaceVariant
                    : Colors.grey.shade200,
                indent: 72,
              ),
              itemBuilder: (_, i) =>
                  _ParticipacaoTile(
                    participacao: _participacoes[i],
                    onTap: () => _verDetalhes(_participacoes[i]),
                    onAprovar: _filtroAtual == 'todas' || _filtroAtual == 'pendente'
                        ? () => _validar(_participacoes[i], 'aprovar')
                        : null,
                    onRejeitar: _filtroAtual == 'todas' || _filtroAtual == 'pendente'
                        ? () => _validar(_participacoes[i], 'rejeitar')
                        : null,
                  ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmpty() {
    final tab = _tabs[_tabController.index];
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Palette.green1,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(tab.icon, size: 44, color: Palette.green7),
          ),
          const SizedBox(height: 20),
          Text(
            'Sem participações ${tab.label.toLowerCase()}',
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'As participações submetidas pelos\nutilizadores aparecem aqui.',
            style: TextStyle(
                fontSize: 13,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// =====================================================
// TILE individual de participação
// =====================================================
class _ParticipacaoTile extends StatelessWidget {
  final Map<String, dynamic> participacao;
  final VoidCallback onTap;
  final VoidCallback? onAprovar;
  final VoidCallback? onRejeitar;

  const _ParticipacaoTile({
    required this.participacao,
    required this.onTap,
    this.onAprovar,
    this.onRejeitar,
  });

  Color get _estadoCor {
    switch (participacao['estado']) {
      case 'aprovada':  return Colors.green;
      case 'rejeitada': return Colors.red;
      default:          return Colors.orange;
    }
  }

  String get _estadoTexto {
    switch (participacao['estado']) {
      case 'aprovada':  return 'Aprovada';
      case 'rejeitada': return 'Rejeitada';
      default:          return 'Pendente';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPendente = participacao['estado'] == 'pendente';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar do utilizador
            CircleAvatar(
              radius: 24,
              backgroundColor: Palette.green1,
              backgroundImage: (participacao['utilizador_foto'] as String?)?.isNotEmpty == true
                  ? NetworkImage(participacao['utilizador_foto'] as String)
                  : null,
              child: (participacao['utilizador_foto'] as String?)?.isNotEmpty == true
                  ? null
                  : Text(
                      (participacao['utilizador_nome'] as String? ?? '?')
                          .substring(0, 1)
                          .toUpperCase(),
                      style: const TextStyle(
                          color: Palette.green7,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nome + badge estado
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          participacao['utilizador_nome'] ?? '—',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _estadoCor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _estadoTexto,
                          style: TextStyle(
                              fontSize: 11,
                              color: _estadoCor,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    participacao['nome_atividade'] ?? '—',
                    style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Submetida: ${participacao['data_submissao_formatada'] ?? ''}',
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.45)),
                  ),
                  // Botões rápidos só para pendentes
                  if (isPendente && (onAprovar != null || onRejeitar != null)) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (onAprovar != null)
                          _ActionChip(
                            label: 'Aprovar',
                            icon: Icons.check,
                            color: Colors.green,
                            onTap: onAprovar!,
                          ),
                        if (onAprovar != null && onRejeitar != null)
                          const SizedBox(width: 8),
                        if (onRejeitar != null)
                          _ActionChip(
                            label: 'Rejeitar',
                            icon: Icons.close,
                            color: Colors.red,
                            onTap: onRejeitar!,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// BOTTOM SHEET com detalhes completos
// =====================================================
class _ParticipacaoDetalhesSheet extends StatelessWidget {
  final Map<String, dynamic> participacao;
  final Future<void> Function(Map<String, dynamic>, String) onValidar;

  const _ParticipacaoDetalhesSheet({
    required this.participacao,
    required this.onValidar,
  });

  @override
  Widget build(BuildContext context) {
    final isPendente = participacao['estado'] == 'pendente';
    final fotoUrl = participacao['foto_url'] as String?;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Conteúdo
          Expanded(
            child: SingleChildScrollView(
              controller: ctrl,
              padding: EdgeInsets.fromLTRB(
                  20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Palette.green1,
                        backgroundImage: (participacao['utilizador_foto'] as String?)?.isNotEmpty == true
                            ? NetworkImage(participacao['utilizador_foto'] as String)
                            : null,
                        child: (participacao['utilizador_foto'] as String?)?.isNotEmpty == true
                            ? null
                            : Text(
                                (participacao['utilizador_nome'] as String? ?? '?')
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: const TextStyle(
                                    color: Palette.green7,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              participacao['utilizador_nome'] ?? '—',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              participacao['utilizador_email'] ?? '',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _InfoRow('Atividade', participacao['nome_atividade'] ?? '—'),
                  _InfoRow('Tipo',
                      participacao['tipo'] == 'voluntariado'
                          ? 'Voluntariado'
                          : 'Projeto Social'),
                  _InfoRow('Data de Participação',
                      participacao['data_participacao_formatada'] ?? '—'),
                  _InfoRow('Data de Submissão',
                      participacao['data_submissao_formatada'] ?? '—'),
                  _InfoRow('Pontos a Atribuir',
                      '${participacao['pontos_atribuir'] ?? 5} pontos'),

                  const SizedBox(height: 16),
                  const Text('Descrição',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Palette.darkSurfaceVariant
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      participacao['descricao_atividade'] ?? '—',
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),

                  // Foto comprovativa
                  if (fotoUrl != null) ...[
                    const SizedBox(height: 20),
                    const Text('Foto Comprovativa',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        fotoUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          height: 120,
                          color: Colors.grey.shade200,
                          child: const Center(
                              child: Icon(Icons.broken_image,
                                  color: Colors.grey, size: 40)),
                        ),
                      ),
                    ),
                  ],

                  // Observações (se rejeitada)
                  if (!isPendente &&
                      participacao['observacoes'] != null &&
                      participacao['observacoes'].toString().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Observações',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Text(
                        participacao['observacoes'],
                        style: const TextStyle(
                            fontSize: 13, color: Colors.red),
                      ),
                    ),
                  ],

                  // Botões de ação (só pendentes)
                  if (isPendente) ...[
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              onValidar(participacao, 'rejeitar');
                            },
                            icon: const Icon(Icons.close,
                                color: Colors.red, size: 18),
                            label: const Text('Rejeitar',
                                style: TextStyle(color: Colors.red)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              onValidar(participacao, 'aprovar');
                            },
                            icon: const Icon(Icons.check,
                                color: Colors.white, size: 18),
                            label: const Text('Aprovar',
                                style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.55))),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _TabInfo {
  final String label;
  final String filtro;
  final IconData icon;
  final Color color;
  const _TabInfo(this.label, this.filtro, this.icon, this.color);
}
