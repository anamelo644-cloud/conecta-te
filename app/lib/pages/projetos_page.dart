// lib/pages/projetos_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/projeto.dart';
import '../main.dart';
import 'projeto_detalhes_page.dart';
import '../services/projeto_service.dart';
import '../utils/color_generator.dart';

class ProjetosPage extends StatefulWidget {
  final bool embedded;
  const ProjetosPage({super.key, this.embedded = false});

  @override
  _ProjetosPageState createState() => _ProjetosPageState();
}

class _ProjetosPageState extends State<ProjetosPage> {
  final _searchController = TextEditingController();
  final Set<String> _tiposSelecionados = {};
  List<String> _tiposDisponiveis = [];
  bool _isLoadingTipos = true;

  @override
  void initState() {
    super.initState();
    _carregarTipos();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).loadProjetos();
    });
  }

  Future<void> _carregarTipos() async {
    final service = ProjetoService();
    final response = await service.getTipos();

    if (response.success && response.data != null) {
      setState(() {
        _tiposDisponiveis = response.data!;
        _isLoadingTipos = false;
      });
    } else {
      setState(() {
        _isLoadingTipos = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    _aplicarFiltros();
  }

  void _aplicarFiltros() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.loadProjetos(search: _searchController.text);
  }

  void _mostrarInfoProjetos() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('O que são Projetos Sociais?'),
        content: const Text(
          'Um projeto social é uma iniciativa criada para apoiar pessoas e '
          'comunidades, com o objetivo de enfrentar desafios sociais. Pode '
          'atuar em áreas como educação, saúde, meio ambiente ou inclusão '
          'social. O seu foco principal não é o lucro, mas sim gerar impacto '
          'positivo e promover melhorias reais na qualidade de vida da '
          'comunidade. Os projetos sociais podem ser desenvolvidos por '
          'associações, ONGs, instituições públicas ou grupos de cidadãos '
          'comprometidos com o bem comum.',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Entendi',
              style: TextStyle(color: Palette.green7),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filtrar por tipo',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Lista de tipos (DINÂMICA)
                    if (_isLoadingTipos)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      ..._tiposDisponiveis.map((tipo) {
                        final isSelected =
                            _tiposSelecionados.contains(tipo.toLowerCase());
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setModalState(() {
                              if (value == true) {
                                _tiposSelecionados.add(tipo.toLowerCase());
                              } else {
                                _tiposSelecionados.remove(tipo.toLowerCase());
                              }
                            });
                          },
                          title: Text(ColorGenerator.formatarTexto(tipo)),
                          activeColor: Palette.green7,
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        );
                      }).toList(),

                    const SizedBox(height: 20),

                    // Botões
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                _tiposSelecionados.clear();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: Palette.green7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Limpar',
                              style: TextStyle(color: Palette.green7),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {});
                              Navigator.pop(context);
                              _aplicarFiltros();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Palette.green7,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _tiposSelecionados.isEmpty
                                  ? 'Aplicar'
                                  : 'Aplicar (${_tiposSelecionados.length})',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Filtrar projetos localmente
  List<Projeto> _filtrarProjetos(List<Projeto> todos) {
    if (_tiposSelecionados.isEmpty) return todos;

    return todos.where((p) {
      return p.tipo != null &&
          _tiposSelecionados.contains(p.tipo!.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(
        title: Row(
          children: [
            const Text('Projetos Sociais'),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _mostrarInfoProjetos,
              child: const Icon(
                Icons.info_outline,
                size: 20,
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
      ),
      body: Column(
            children: [
              // Barra de pesquisa + Botão Filtrar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Pesquisar projetos...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearch();
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSubmitted: (_) => _onSearch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Botão Filtrar
                    Container(
                      decoration: BoxDecoration(
                        color: _tiposSelecionados.isEmpty
                            ? Theme.of(context).cardColor
                            : Palette.green1,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _tiposSelecionados.isEmpty
                              ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300)
                              : Palette.green7,
                          width: 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.tune),
                            onPressed: _mostrarFiltros,
                            color: _tiposSelecionados.isEmpty
                                ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkTextSecondary : Colors.grey.shade700)
                                : Palette.green7,
                            tooltip: 'Filtrar',
                          ),
                          // Badge com contador
                          if (_tiposSelecionados.isNotEmpty)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Palette.green7,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '${_tiposSelecionados.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de projetos
              Expanded(
                child: Consumer<AppProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoadingProjetos) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Aplicar filtros localmente
                    final projetosFiltrados =
                        _filtrarProjetos(provider.projetos);

                    if (projetosFiltrados.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.work,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              _tiposSelecionados.isEmpty
                                  ? 'Nenhum projeto disponível'
                                  : 'Nenhum projeto encontrado com estes filtros',
                              style: const TextStyle(
                                  fontSize: 16, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => provider.loadProjetos(),
                      child: ListView.builder(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                        itemCount: projetosFiltrados.length,
                        itemBuilder: (context, index) {
                          final projeto = projetosFiltrados[index];
                          return _ProjetoCard(projeto: projeto);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }
}

class _ProjetoCard extends StatelessWidget {
  final Projeto projeto;

  const _ProjetoCard({required this.projeto});

  Color _getColorByType() {
    if (projeto.tipo == null) return Palette.green7;
    return ColorGenerator.gerarCor(projeto.tipo!);
  }

  String _getTipoTexto() {
    if (projeto.tipo == null) return '';
    return ColorGenerator.formatarTexto(projeto.tipo!).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cor = _getColorByType();
    final tipoTexto = _getTipoTexto();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjetoDetalhesPage(projeto: projeto),
          ),
        );
      },
      child: Container(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      projeto.nome,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: cor,
                      ),
                    ),
                  ),
                  if (tipoTexto.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,                      ),
                      decoration: BoxDecoration(
                        color: cor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: cor,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _getTipoTexto(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: cor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              if (projeto.descricaoCurta != null)
                Text(
                  projeto.descricaoCurta!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              if (projeto.organizacao != null)
                Row(
                  children: [
                    Icon(Icons.business, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        projeto.organizacao!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              if (projeto.localizacao != null)
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        projeto.localizacao!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.verified_user, size: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                  const SizedBox(width: 4),
                  Text(
                    'Publicado por: ${projeto.publicadoPor}',
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    projeto.estado == 'ativo'
                        ? Icons.check_circle
                        : Icons.pause_circle,
                    size: 16,
                    color: projeto.estado == 'ativo'
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    projeto.estado == 'ativo' ? 'Projeto Ativo' : 'Suspenso',
                    style: TextStyle(
                      color: projeto.estado == 'ativo'
                          ? Colors.green
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
