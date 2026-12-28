// lib/pages/eventos_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/evento.dart';
import '../main.dart';
import '../services/evento_service.dart';
import '../utils/color_generator.dart';
import 'evento_detalhes_page.dart';

class EventosPage extends StatefulWidget {
  final bool embedded;
  const EventosPage({super.key, this.embedded = false});

  @override
  _EventosPageState createState() => _EventosPageState();
}

class _EventosPageState extends State<EventosPage> {
  final _searchController = TextEditingController();
  final Set<String> _categoriasSelecionadas = {};
  List<String> _categoriasDisponiveis = [];
  bool _isLoadingCategorias = true;

  // Filtros de data
  DateTime? _dataInicio;
  DateTime? _dataFim;

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).loadEventos();
    });
  }

  Future<void> _carregarCategorias() async {
    final service = EventoService();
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

    // Converter datas para string no formato YYYY-MM-DD
    String? dataInicioStr;
    String? dataFimStr;

    if (_dataInicio != null) {
      dataInicioStr = DateFormat('yyyy-MM-dd').format(_dataInicio!);
    }

    if (_dataFim != null) {
      dataFimStr = DateFormat('yyyy-MM-dd').format(_dataFim!);
    }

    provider.loadEventos(
      search: _searchController.text,
      dataInicio: dataInicioStr,
      dataFim: dataFimStr,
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
              child: SingleChildScrollView(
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
                            'Filtrar eventos',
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
                      const SizedBox(height: 20),

                      // FILTROS DE DATA
                      const Text(
                        'Período',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Palette.green7,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Data de Início
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dataInicio ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                            locale: const Locale('pt', 'PT'),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Palette.green7,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setModalState(() {
                              _dataInicio = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      color: Palette.green7, size: 20),
                                  const SizedBox(width: 12),
                                  Text(
                                    _dataInicio == null
                                        ? 'Data de início'
                                        : DateFormat('dd/MM/yyyy')
                                            .format(_dataInicio!),
                                    style: TextStyle(
                                      color: _dataInicio == null
                                          ? Colors.grey
                                          : Theme.of(context).colorScheme.onSurface,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              if (_dataInicio != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setModalState(() {
                                      _dataInicio = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Data de Fim
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dataFim ?? DateTime.now(),
                            firstDate: _dataInicio ?? DateTime(2020),
                            lastDate: DateTime(2030),
                            locale: const Locale('pt', 'PT'),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Palette.green7,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setModalState(() {
                              _dataFim = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      color: Palette.green7, size: 20),
                                  const SizedBox(width: 12),
                                  Text(
                                    _dataFim == null
                                        ? 'Data de fim'
                                        : DateFormat('dd/MM/yyyy')
                                            .format(_dataFim!),
                                    style: TextStyle(
                                      color: _dataFim == null
                                          ? Colors.grey
                                          : Theme.of(context).colorScheme.onSurface,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              if (_dataFim != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setModalState(() {
                                      _dataFim = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // FILTROS DE CATEGORIA
                      const Text(
                        'Categoria',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Palette.green7,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Lista de categorias
                      if (_isLoadingCategorias)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        ..._categoriasDisponiveis.map((categoria) {
                          final isSelected =
                              _categoriasSelecionadas.contains(categoria.toLowerCase());
                          return CheckboxListTile(
                            value: isSelected,
                            onChanged: (value) {
                              setModalState(() {
                                if (value == true) {
                                  _categoriasSelecionadas.add(categoria.toLowerCase());
                                } else {
                                  _categoriasSelecionadas.remove(categoria.toLowerCase());
                                }
                              });
                            },
                            title: Text(ColorGenerator.formatarTexto(categoria)),
                            activeColor: Palette.green7,
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                          );
                        }),

                      const SizedBox(height: 20),

                      // Botões
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setModalState(() {
                                  _categoriasSelecionadas.clear();
                                  _dataInicio = null;
                                  _dataFim = null;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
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
                                // Atualizar o estado principal com os valores do modal
                                setState(() {});
                                Navigator.pop(context);
                                _aplicarFiltros();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.green7,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _getFiltrosAtivosTexto(),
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
            ),
          );
        },
      ),
    );
  }

  String _getFiltrosAtivosTexto() {
    int totalFiltros = _categoriasSelecionadas.length;
    if (_dataInicio != null) totalFiltros++;
    if (_dataFim != null) totalFiltros++;

    return totalFiltros == 0 ? 'Aplicar' : 'Aplicar ($totalFiltros)';
  }

  int _getTotalFiltrosAtivos() {
    int total = _categoriasSelecionadas.length;
    if (_dataInicio != null) total++;
    if (_dataFim != null) total++;
    return total;
  }

  // Filtrar eventos localmente por categoria e datas
  List<Evento> _filtrarEventos(List<Evento> todos) {
    return todos.where((evento) {
      // Filtrar por categoria
      final label = evento.categoriaNome ?? evento.tipo;
      bool passaCategoria = _categoriasSelecionadas.isEmpty ||
          (label != null &&
              _categoriasSelecionadas.contains(label.toLowerCase()));

      if (!passaCategoria) return false;

      // Filtrar por data
      if (evento.data != null) {
        try {
          final dataEvento = DateTime.parse(evento.data!);

          // Verificar data de início
          if (_dataInicio != null) {
            final dataInicioComparar = DateTime(
                _dataInicio!.year, _dataInicio!.month, _dataInicio!.day);
            final dataEventoComparar =
                DateTime(dataEvento.year, dataEvento.month, dataEvento.day);

            if (dataEventoComparar.isBefore(dataInicioComparar)) {
              return false;
            }
          }

          // Verificar data de fim
          if (_dataFim != null) {
            final dataFimComparar =
                DateTime(_dataFim!.year, _dataFim!.month, _dataFim!.day);
            final dataEventoComparar =
                DateTime(dataEvento.year, dataEvento.month, dataEvento.day);

            if (dataEventoComparar.isAfter(dataFimComparar)) {
              return false;
            }
          }
        } catch (e) {
          // Se houver erro ao fazer parse da data, incluir o evento
          return true;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final totalFiltros = _getTotalFiltrosAtivos();

    return Scaffold(
      appBar: widget.embedded ? null : AppBar(
        title: const Text('Eventos'),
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
                          hintText: 'Pesquisar eventos...',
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
                        color:
                            totalFiltros == 0 ? Theme.of(context).cardColor : Palette.green1,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: totalFiltros == 0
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
                            color: totalFiltros == 0
                                ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkTextSecondary : Colors.grey.shade700)
                                : Palette.green7,
                            tooltip: 'Filtrar',
                          ),
                          // Badge com contador
                          if (totalFiltros > 0)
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
                                  '$totalFiltros',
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

              // Lista de eventos
              Expanded(
                child: Consumer<AppProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoadingEventos) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Aplicar filtros localmente (tipo)
                    final eventosFiltrados = _filtrarEventos(provider.eventos);

                    if (eventosFiltrados.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.event,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              totalFiltros == 0
                                  ? 'Nenhum evento disponível'
                                  : 'Nenhum evento encontrado com estes filtros',
                              style: const TextStyle(
                                  fontSize: 16, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => provider.loadEventos(),
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: 16,
                          right: 16,
                          top: 16,
                          bottom: 100 + MediaQuery.of(context).padding.bottom,
                        ),
                        itemCount: eventosFiltrados.length,
                        itemBuilder: (context, index) {
                          final evento = eventosFiltrados[index];
                          return _EventoCard(evento: evento);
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

class _EventoCard extends StatelessWidget {
  final Evento evento;

  const _EventoCard({required this.evento});

  Color _getColorByCategory() {
    final label = evento.categoriaNome ?? evento.tipo;
    if (label == null) return Palette.green5;
    return ColorGenerator.gerarCor(label);
  }

  String _getCategoriaTexto() {
    final label = evento.categoriaNome ?? evento.tipo;
    if (label == null) return '';
    return ColorGenerator.formatarTexto(label).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cor = _getColorByCategory();
    final categoriaTexto = _getCategoriaTexto();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetalhes(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      evento.nome,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: cor,
                      ),
                    ),
                  ),
                  if (categoriaTexto.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: cor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: cor),
                      ),
                      child: Text(
                        categoriaTexto,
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
              if (evento.localizacao != null)
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        evento.localizacao!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              if (evento.dataFormatada != null)
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Text(
                      evento.dataFormatada!,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    ),
                    if (evento.hora != null) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.access_time,
                          size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      const SizedBox(width: 4),
                      Text(
                        evento.hora!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ],
                    if (evento.diasAteEvento != null &&
                        !evento.eventoPassed) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(${evento.diasAteEvento} dias)',
                        style: const TextStyle(
                          color: Palette.green7,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.verified_user, size: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                  const SizedBox(width: 4),
                  Text(
                    'Publicado por: ${evento.publicadoPor}',
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    evento.eventoPassed
                        ? Icons.event_busy
                        : Icons.event_available,
                    size: 16,
                    color: evento.eventoPassed ? Colors.red : Colors.green,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    evento.eventoPassed
                        ? 'Evento já decorreu'
                        : 'Evento disponível',
                    style: TextStyle(
                      color: evento.eventoPassed ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (evento.totalParticipantes > 0) ...[
                    Icon(Icons.people, size: 16, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Text(
                      '${evento.totalParticipantes} participantes',
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetalhes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventoDetalhesPage(evento: evento),
      ),
    );
  }
}
