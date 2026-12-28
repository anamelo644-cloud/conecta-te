// lib/pages/voluntariados_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/voluntariado.dart';
import '../main.dart';
import 'voluntariado_detalhes_page.dart';
import '../services/voluntariado_service.dart';
import '../utils/color_generator.dart';

class VoluntariadosPage extends StatefulWidget {
  final bool embedded;
  const VoluntariadosPage({super.key, this.embedded = false});

  @override
  _VoluntariadosPageState createState() => _VoluntariadosPageState();
}

class _VoluntariadosPageState extends State<VoluntariadosPage> {
  final _searchController = TextEditingController();
  final Set<String> _categoriasSelecionadas = {};
  List<String> _categoriasDisponiveis = [];
  bool _isLoadingCategorias = true;

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).loadVoluntariados();
    });
  }

  Future<void> _carregarCategorias() async {
    final service = VoluntariadoService();
    final response = await service.getCategorias();

    if (response.success && response.data != null) {
      setState(() {
        _categoriasDisponiveis = response.data!;
        _isLoadingCategorias = false;
      });
    } else {
      setState(() {
        _isLoadingCategorias = false;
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
    provider.loadVoluntariados(search: _searchController.text);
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
                          'Filtrar por categoria',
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

                    // Lista de categorias (DINÂMICA)
                    if (_isLoadingCategorias)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      ..._categoriasDisponiveis.map((categoria) {
                        final isSelected = _categoriasSelecionadas
                            .contains(categoria.toLowerCase());
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setModalState(() {
                              if (value == true) {
                                _categoriasSelecionadas
                                    .add(categoria.toLowerCase());
                              } else {
                                _categoriasSelecionadas
                                    .remove(categoria.toLowerCase());
                              }
                            });
                          },
                          title: Text(ColorGenerator.formatarTexto(categoria)),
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
                                _categoriasSelecionadas.clear();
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
                              _categoriasSelecionadas.isEmpty
                                  ? 'Aplicar'
                                  : 'Aplicar (${_categoriasSelecionadas.length})',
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

  // Filtrar voluntariados localmente
  List<Voluntariado> _filtrarVoluntariados(List<Voluntariado> todos) {
    if (_categoriasSelecionadas.isEmpty) return todos;

    return todos.where((v) {
      return _categoriasSelecionadas.contains(v.categoria.toLowerCase());
    }).toList();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: widget.embedded ? null : AppBar(
      title: const Text('Voluntariados'),
      centerTitle: false,
      backgroundColor: Palette.green7,
      foregroundColor: Colors.white,
    ),
    body: Stack(
      children: [
        Column(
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
                        hintText: 'Pesquisar voluntariados...',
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
                      color: _categoriasSelecionadas.isEmpty
                          ? Theme.of(context).cardColor
                          : Palette.green1,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _categoriasSelecionadas.isEmpty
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
                          color: _categoriasSelecionadas.isEmpty
                              ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkTextSecondary : Colors.grey.shade700)
                              : Palette.green7,
                          tooltip: 'Filtrar',
                        ),
                        // Badge com contador
                        if (_categoriasSelecionadas.isNotEmpty)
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
                                '${_categoriasSelecionadas.length}',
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

            // Lista de voluntariados
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoadingVoluntariados) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Aplicar filtros localmente
                  final voluntariosFiltrados =
                      _filtrarVoluntariados(provider.voluntariados);

                  if (voluntariosFiltrados.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.volunteer_activism,
                              size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            _categoriasSelecionadas.isEmpty
                                ? 'Nenhum voluntariado disponível'
                                : 'Nenhum voluntariado encontrado com estes filtros',
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => provider.loadVoluntariados(),
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                      itemCount: voluntariosFiltrados.length,
                      itemBuilder: (context, index) {
                        final voluntariado = voluntariosFiltrados[index];
                        return _VoluntariadoCard(voluntariado: voluntariado);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
}

class _VoluntariadoCard extends StatelessWidget {
  final Voluntariado voluntariado;

  const _VoluntariadoCard({required this.voluntariado});

  Color _getColorByCategoria() {
    return ColorGenerator.gerarCor(voluntariado.categoria);
  }

  String _getCategoriaTexto() {
    return ColorGenerator.formatarTexto(voluntariado.categoria).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cor = _getColorByCategoria();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                VoluntariadoDetalhesPage(voluntariado: voluntariado),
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
                      voluntariado.nome,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: cor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cor,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      _getCategoriaTexto(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: cor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (voluntariado.descricaoCurta.isNotEmpty)
                Text(
                  voluntariado.descricaoCurta,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              if (voluntariado.organizacao.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.business, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        voluntariado.organizacao,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              if (voluntariado.localizacao.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        voluntariado.localizacao,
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
                    'Publicado por: ${voluntariado.publicadoPor}',
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    voluntariado.estado == 'ativo'
                        ? Icons.check_circle
                        : Icons.pause_circle,
                    size: 16,
                    color: voluntariado.estado == 'ativo'
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    voluntariado.estado == 'ativo'
                        ? 'Projeto Ativo'
                        : 'Suspenso',
                    style: TextStyle(
                      color: voluntariado.estado == 'ativo'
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
