// lib/pages/institution/institution_conteudos_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../models/conteudo_instituicao.dart';
import '../../models/evento.dart';
import '../../models/voluntariado.dart';
import '../../models/projeto.dart';
import '../../models/donativo.dart';
import '../../main.dart';
import '../evento_detalhes_page.dart';
import '../voluntariado_detalhes_page.dart';
import '../projeto_detalhes_page.dart';
import '../donativo_detalhes_page.dart';
import 'institution_editar_page.dart';

class InstitutionConteudosPage extends StatefulWidget {
  const InstitutionConteudosPage({super.key});

  @override
  State<InstitutionConteudosPage> createState() => _InstitutionConteudosPageState();
}

class _InstitutionConteudosPageState extends State<InstitutionConteudosPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _filtroStatus;

  static const List<({String label, String? tipo})> _tabs = [
    (label: 'Todos',     tipo: null),
    (label: 'Eventos',   tipo: 'evento'),
    (label: 'Volunt.',   tipo: 'voluntariado'),
    (label: 'Projetos',  tipo: 'projeto'),
    (label: 'Donativos', tipo: 'donativo'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ConteudoInstituicao> _filtrar(List<ConteudoInstituicao> lista) {
    if (_filtroStatus == null) return lista;
    return lista.where((c) => c.status.toLowerCase() == _filtroStatus).toList();
  }

  List<ConteudoInstituicao> _conteudosParaTab(InstitutionProvider provider, String? tipo) {
    final base = tipo == null
        ? provider.conteudos
        : provider.conteudos.where((c) => c.tipoConteudo == tipo).toList();
    return _filtrar(base);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Os Meus Conteúdos'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
          tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (_filtroStatus != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onSelected: (value) {
              setState(() {
                _filtroStatus = value == 'todos' ? null : value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'todos', child: Text('Todos os estados')),
              const PopupMenuItem(value: 'pendente', child: Text('Pendentes')),
              const PopupMenuItem(value: 'aprovado', child: Text('Aprovados')),
              const PopupMenuItem(value: 'rejeitado', child: Text('Rejeitados')),
            ],
          ),
        ],
      ),
      body: Consumer<InstitutionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingConteudos) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: _tabs.map((t) {
              final lista = _conteudosParaTab(provider, t.tipo);
              return RefreshIndicator(
                onRefresh: () => provider.loadConteudos(),
                child: lista.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: lista.length,
                        itemBuilder: (context, index) =>
                            _buildCard(context, lista[index], provider),
                      ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        Column(
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              'Nenhum conteúdo encontrado',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _filtroStatus != null
                  ? 'Tente alterar o filtro de estado'
                  : 'Comece por criar um novo conteúdo',
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    ConteudoInstituicao conteudo,
    InstitutionProvider provider,
  ) {
    // Ícone do tipo de conteúdo
    final IconData tipoIcon;
    switch (conteudo.tipoConteudo.toLowerCase()) {
      case 'evento':
        tipoIcon = Icons.event_outlined;
        break;
      case 'voluntariado':
        tipoIcon = Icons.volunteer_activism_outlined;
        break;
      case 'donativo':
        tipoIcon = Icons.card_giftcard_outlined;
        break;
      default:
        tipoIcon = Icons.assignment_outlined;
    }

    // Cor e ícone do estado
    final Color statusColor;
    final IconData statusIcon;
    final String statusLabel;
    switch (conteudo.status.toLowerCase()) {
      case 'aprovado':
        statusColor = const Color(0xFF2E7D32);
        statusIcon = Icons.check_circle_outline;
        statusLabel = 'Aprovado';
        break;
      case 'rejeitado':
        statusColor = const Color(0xFFC62828);
        statusIcon = Icons.cancel_outlined;
        statusLabel = 'Rejeitado';
        break;
      default:
        statusColor = const Color(0xFFE65100);
        statusIcon = Icons.schedule_outlined;
        statusLabel = 'Pendente';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: statusColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Linha principal: ícone + nome + badge de estado
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Palette.green1,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(tipoIcon, color: Palette.green7, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conteudo.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        conteudo.tipoConteudoLabel,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Badge de estado
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Data de criação
            Text(
              'Criado em: ${_formatDate(conteudo.dataCriacao)}',
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
            ),

            // Motivo de rejeição (quando existe)
            if (conteudo.isRejeitado &&
                conteudo.mensagemAdmin != null &&
                conteudo.mensagemAdmin!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 13, color: statusColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      conteudo.mensagemAdmin!,
                      style: TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // Botões de ação — sempre presentes
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPreview(context, conteudo),
                    icon: const Icon(Icons.visibility_outlined, size: 14),
                    label: const Text('Pré-visualizar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue[700],
                      side: BorderSide(color: Colors.blue[300]!),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      alignment: Alignment.centerLeft,
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InstitutionEditarPage(conteudo: conteudo),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 14),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.green7,
                      side: const BorderSide(color: Palette.green7),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDeleteDialog(context, conteudo, provider),
                    icon: const Icon(Icons.delete_outline, size: 14),
                    label: const Text('Eliminar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[600],
                      side: BorderSide(color: Colors.red[300]!),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openPreview(BuildContext context, ConteudoInstituicao c) {
    Widget? page;

    switch (c.tipoConteudo.toLowerCase()) {
      case 'evento':
        final eventDate = c.data != null ? DateTime.tryParse(c.data!) : null;
        page = EventoDetalhesPage(
          evento: Evento(
            id: c.id,
            nome: c.nome,
            descricao: c.descricao,
            localizacao: c.localizacao,
            tipo: c.tipo,
            data: c.data,
            hora: c.hora,
            imagemUrl: c.imagemUrl,
            eventoPassed: eventDate != null && eventDate.isBefore(DateTime.now()),
            totalParticipantes: 0,
            responsavel: c.responsavel,
            organizacao: c.organizacao,
            contactoEmail: c.contactoEmail,
            contactoTelefone: c.contactoTelefone,
          ),
        );
        break;
      case 'voluntariado':
        page = VoluntariadoDetalhesPage(
          voluntariado: Voluntariado(
            id: c.id,
            nome: c.nome,
            descricao: c.descricao,
            descricaoCurta: c.descricaoCurta ?? '',
            localizacao: c.localizacao ?? '',
            tipo: c.tipo ?? '',
            categoria: c.categoria ?? '',
            dataInicio: c.dataInicio != null ? DateTime.tryParse(c.dataInicio!) : null,
            dataFim: c.dataFim != null ? DateTime.tryParse(c.dataFim!) : null,
            horario: c.horario ?? '',
            vagasDisponiveis: c.vagasDisponiveis ?? 0,
            vagasTotais: c.vagasTotais ?? 0,
            organizacao: c.organizacao ?? '',
            responsavel: c.responsavel ?? '',
            contactoEmail: c.contactoEmail ?? '',
            contactoTelefone: c.contactoTelefone ?? '',
            pontosVoluntariado: c.pontosVoluntariado ?? 20,
            estado: c.status == 'aprovado' ? 'ativo' : 'inativo',
            imagemUrl: c.imagemUrl,
            tarefas: c.tarefas ?? '',
            requisitos: c.requisitos ?? '',
            beneficios: c.beneficios ?? '',
            voluntariadoTerminou: false,
            disponivel: true,
            idadeMinima: c.idadeMinima,
          ),
        );
        break;
      case 'projeto':
        page = ProjetoDetalhesPage(
          projeto: Projeto(
            id: c.id,
            nome: c.nome,
            descricao: c.descricao,
            descricaoCurta: c.descricaoCurta,
            localizacao: c.localizacao,
            tipo: c.tipo,
            dataInicio: c.dataInicio,
            dataFim: c.dataFim,
            responsavel: c.responsavel,
            organizacao: c.organizacao,
            contactoEmail: c.contactoEmail,
            contactoTelefone: c.contactoTelefone,
            website: c.website,
            imagemUrl: c.imagemUrl,
            estado: c.status == 'aprovado' ? 'ativo' : 'inativo',
            publicoAlvo: c.publicoAlvo,
            objetivos: c.objetivos,
          ),
        );
        break;
      case 'donativo':
        page = DonativoDetalhesPage(
          donativo: Donativo(
            id: c.id,
            nome: c.nome,
            descricao: c.descricao,
            descricaoCurta: c.descricaoCurta ?? '',
            organizacao: c.organizacao ?? '',
            localizacao: c.localizacao ?? '',
            tipo: c.tipo ?? '',
            categoria: c.categoria ?? '',
            estado: c.status == 'aprovado' ? 'ativo' : 'inativo',
            imagemUrl: c.imagemUrl,
            itensPrecisos: c.itensPrecisos ?? '',
            comoDoar: c.comoDoar ?? '',
            horarioRecepcao: c.horarioRecepcao ?? '',
            contactoEmail: c.contactoEmail ?? '',
            contactoTelefone: c.contactoTelefone,
          ),
        );
        break;
    }

    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page!));
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  void _showDeleteDialog(
    BuildContext context,
    ConteudoInstituicao conteudo,
    InstitutionProvider provider,
  ) {
    final motivoController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red[700]),
            const SizedBox(width: 8),
            const Text('Eliminar Conteúdo'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tem a certeza que deseja eliminar:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.article_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      conteudo.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 12),
            Text(
              'Esta ação não pode ser desfeita.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 13),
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
              final success = await provider.deleteConteudo(
                tipoConteudo: conteudo.tipoConteudo,
                conteudoId: conteudo.id,
                motivo: motivoController.text.trim(),
              );
              if (context.mounted) {
                if (success) {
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
                              backgroundColor: Colors.red[50],
                              child: Icon(Icons.delete_forever, color: Colors.red[700], size: 40),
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
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage ?? 'Erro ao eliminar'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
