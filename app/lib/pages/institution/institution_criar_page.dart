// lib/pages/institution/institution_criar_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../services/foto_service.dart';
import '../../main.dart';

const List<String> _zonasPorto = [
  'Porto',
  'Vila Nova de Gaia',
  'Matosinhos',
  'Maia',
  'Gondomar',
  'Valongo',
  'Vila do Conde',
  'Póvoa de Varzim',
  'Santo Tirso',
  'Trofa',
  'Paredes',
  'Penafiel',
  'Paços de Ferreira',
  'Espinho',
  'Santa Maria da Feira',
  'Arouca',
  'Oliveira de Azeméis',
  'São João da Madeira',
];

class InstitutionCriarPage extends StatefulWidget {
  final String? tipoInicial;

  const InstitutionCriarPage({super.key, this.tipoInicial});

  @override
  State<InstitutionCriarPage> createState() => _InstitutionCriarPageState();
}

class _InstitutionCriarPageState extends State<InstitutionCriarPage> {
  String _tipoSelecionado = 'evento';
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Controllers comuns
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _localizacaoController = TextEditingController();
  final _moradaController = TextEditingController();
  final _tipoController = TextEditingController();

  // Controllers de Evento
  final _dataController = TextEditingController();
  final _horaController = TextEditingController();
  final _siteInscricaoController = TextEditingController();

  // Controllers de Voluntariado
  final _categoriaController = TextEditingController();
  final _dataInicioController = TextEditingController();
  final _dataFimController = TextEditingController();
  final _horarioController = TextEditingController();
  final _duracaoController = TextEditingController();
  final _vagasController = TextEditingController();
  final _responsavelController = TextEditingController();
  final _organizacaoController = TextEditingController();
  final _emailContactoController = TextEditingController();
  final _telefoneContactoController = TextEditingController();
  final _requisitosController = TextEditingController();

  // Controllers de Projeto
  final _objetivosController = TextEditingController();
  final _publicoAlvoController = TextEditingController();

  // Controller de Website
  final _websiteController = TextEditingController();

  // Controllers de Donativo
  final _itensPrecisosController = TextEditingController();
  final _comoDoarController = TextEditingController();
  final _horarioRecepcaoController = TextEditingController();

  // Controllers de Voluntariado extras
  final _beneficiosController = TextEditingController();
  final _tarefasController = TextEditingController();

  // Dropdowns de Voluntariado
  String? _voluntariadoCategoria;
  String? _voluntariadoTipo;
  String? _voluntariadoExperiencia;
  String? _voluntariadoDestinadoA;
  final _categoriaOutroController = TextEditingController();

  // Dropdowns de Evento
  String? _eventoCategoria;
  final _eventoOutroController = TextEditingController();

  // Dropdowns de Projeto
  String? _projetoCategoria;
  String? _projetoDestinadoA;
  final _projetoCategoriaOutroController = TextEditingController();

  // Dropdowns de Donativo
  String? _donativoTipo;
  final _donativoTipoOutroController = TextEditingController();

  // Imagem selecionada
  File? _imagemSelecionada;
  bool _isUploadingImage = false;

  bool _eventoPago = false;
  final _precoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.tipoInicial != null) {
      _tipoSelecionado = widget.tipoInicial!;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nomeController.dispose();
    _descricaoController.dispose();
    _localizacaoController.dispose();
    _moradaController.dispose();
    _tipoController.dispose();
    _dataController.dispose();
    _horaController.dispose();
    _siteInscricaoController.dispose();
    _categoriaController.dispose();
    _dataInicioController.dispose();
    _dataFimController.dispose();
    _horarioController.dispose();
    _duracaoController.dispose();
    _vagasController.dispose();
    _responsavelController.dispose();
    _organizacaoController.dispose();
    _emailContactoController.dispose();
    _telefoneContactoController.dispose();
    _requisitosController.dispose();
    _beneficiosController.dispose();
    _tarefasController.dispose();
    _objetivosController.dispose();
    _publicoAlvoController.dispose();
    _precoController.dispose();
    _websiteController.dispose();
    _itensPrecisosController.dispose();
    _comoDoarController.dispose();
    _horarioRecepcaoController.dispose();
    _categoriaOutroController.dispose();
    _projetoCategoriaOutroController.dispose();
    _eventoOutroController.dispose();
    _donativoTipoOutroController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    DateTime firstDate = DateTime.now();
    DateTime initialDate = DateTime.now();

    // Se estamos a selecionar a data de fim e já existe data de início,
    // o picker começa na data de início
    if (controller == _dataFimController && _dataInicioController.text.trim().isNotEmpty) {
      final inicio = DateTime.tryParse(_dataInicioController.text.trim());
      if (inicio != null) {
        firstDate = inicio;
        if (initialDate.isBefore(inicio)) {
          initialDate = inicio;
        }
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: const Locale('pt', 'PT'),
    );
    if (picked != null) {
      controller.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }

  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) return null;
    final urlRegex = RegExp(r'^https?:\/\/.+\..+');
    if (!urlRegex.hasMatch(value)) {
      return 'URL inválido. Deve começar com http:// ou https://';
    }
    return null;
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Escolher Imagem',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.photo_library, color: Palette.green7),
                ),
                title: const Text('Galeria'),
                subtitle: const Text('Escolher da galeria de fotos'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final file = await FotoService.selecionarFoto();
                  if (file != null) {
                    setState(() => _imagemSelecionada = file);
                  }
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.camera_alt, color: Palette.green7),
                ),
                title: const Text('Câmara'),
                subtitle: const Text('Tirar uma nova foto'),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final file = await FotoService.tirarFoto();
                    if (file != null && mounted) {
                      setState(() => _imagemSelecionada = file);
                    }
                  } catch (e) { /* câmara cancelada ou erro de permissão */ }
                },
              ),
              if (_imagemSelecionada != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(Icons.delete, color: Colors.red),
                  ),
                  title: const Text('Remover imagem'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _imagemSelecionada = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor preencha todos os campos obrigatórios'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validação: data de fim não pode ser anterior à data de início
    if (_dataInicioController.text.trim().isNotEmpty &&
        _dataFimController.text.trim().isNotEmpty) {
      final inicio = DateTime.tryParse(_dataInicioController.text.trim());
      final fim = DateTime.tryParse(_dataFimController.text.trim());
      if (inicio != null && fim != null && fim.isBefore(inicio)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('A data de fim não pode ser anterior à data de início.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    final provider = Provider.of<InstitutionProvider>(context, listen: false);

    // Upload da imagem se selecionada (usar endpoint de conteúdo)
    String? imagemUrl;
    if (_imagemSelecionada != null) {
      setState(() => _isUploadingImage = true);
      imagemUrl = await FotoService.uploadContentImage(_imagemSelecionada!);
      if (!mounted) return;
      setState(() => _isUploadingImage = false);

      if (imagemUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao fazer upload da imagem. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    final website = _websiteController.text.trim().isNotEmpty
        ? _websiteController.text.trim()
        : null;

    // Combinar localização (zona) + morada completa
    String localizacaoFinal = _localizacaoController.text.trim();
    if (_moradaController.text.trim().isNotEmpty) {
      if (localizacaoFinal.isNotEmpty) {
        localizacaoFinal = '$localizacaoFinal, ${_moradaController.text.trim()}';
      } else {
        localizacaoFinal = _moradaController.text.trim();
      }
    }

    bool success = false;

    switch (_tipoSelecionado) {
      case 'evento':
        final eventoTipoFinal = _eventoCategoria == 'Outro'
            ? _eventoOutroController.text.trim().toLowerCase()
            : (_eventoCategoria?.toLowerCase() ?? 'outro');

        success = await provider.createEvento(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          data: _dataController.text.trim(),
          hora: _horaController.text.trim(),
          localizacao: localizacaoFinal,
          tipo: eventoTipoFinal,
          siteInscricao: _siteInscricaoController.text.trim().isNotEmpty
              ? _siteInscricaoController.text.trim()
              : null,
          eventoPago: _eventoPago,
          preco: _eventoPago && _precoController.text.isNotEmpty
              ? double.tryParse(_precoController.text)
              : null,
          imagemUrl: imagemUrl,
          responsavel: _responsavelController.text.trim().isNotEmpty
              ? _responsavelController.text.trim()
              : null,
          organizacao: _organizacaoController.text.trim().isNotEmpty
              ? _organizacaoController.text.trim()
              : null,
          contactoEmail: _emailContactoController.text.trim().isNotEmpty
              ? _emailContactoController.text.trim()
              : null,
          contactoTelefone: _telefoneContactoController.text.trim().isNotEmpty
              ? _telefoneContactoController.text.trim()
              : null,
        );
        break;

      case 'voluntariado':
        // Determinar categoria final (se "Outro", usar o texto manual)
        final categoriaFinal = _voluntariadoCategoria == 'Outro'
            ? _categoriaOutroController.text.trim()
            : (_voluntariadoCategoria ?? 'Apoio Social');

        success = await provider.createVoluntariado(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          localizacao: localizacaoFinal,
          tipo: (_voluntariadoTipo ?? 'Pontual').toLowerCase(),
          categoria: categoriaFinal,
          dataInicio: _dataInicioController.text.trim().isNotEmpty
              ? _dataInicioController.text.trim()
              : DateTime.now().toString().substring(0, 10),
          horario: _horarioController.text.trim(),
          duracaoEstimada: _duracaoController.text.trim().isNotEmpty ? _duracaoController.text.trim() : '2 horas',
          vagasDisponiveis: int.tryParse(_vagasController.text) ?? 10,
          vagasTotais: int.tryParse(_vagasController.text) ?? 10,
          responsavel: _responsavelController.text.trim(),
          organizacao: _organizacaoController.text.trim(),
          contactoEmail: _emailContactoController.text.trim(),
          contactoTelefone: _telefoneContactoController.text.trim(),
          dataFim: _dataFimController.text.trim().isNotEmpty ? _dataFimController.text.trim() : null,
          requisitos: _requisitosController.text.trim().isNotEmpty ? _requisitosController.text.trim() : null,
          beneficios: _beneficiosController.text.trim().isNotEmpty ? _beneficiosController.text.trim() : null,
          tarefas: _tarefasController.text.trim().isNotEmpty ? _tarefasController.text.trim() : null,
          experienciaNecessaria: (_voluntariadoExperiencia ?? 'Nenhuma').toLowerCase(),
          publicoAlvo: _voluntariadoDestinadoA ?? 'ajudantes',
          imagemUrl: imagemUrl,
          website: website,
        );
        break;

      case 'projeto':
        // Determinar categoria final do projeto
        final projetoCategoriaFinal = _projetoCategoria == 'Outro'
            ? _projetoCategoriaOutroController.text.trim()
            : (_projetoCategoria ?? 'Apoio Social');

        success = await provider.createProjeto(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          responsavel: _responsavelController.text.trim(),
          organizacao: _organizacaoController.text.trim(),
          contactoEmail: _emailContactoController.text.trim(),
          contactoTelefone: _telefoneContactoController.text.trim(),
          localizacao: localizacaoFinal.isNotEmpty ? localizacaoFinal : null,
          tipo: projetoCategoriaFinal,
          dataInicio: _dataInicioController.text.trim().isNotEmpty ? _dataInicioController.text.trim() : null,
          dataFim: _dataFimController.text.trim().isNotEmpty ? _dataFimController.text.trim() : null,
          objetivos: _objetivosController.text.trim().isNotEmpty ? _objetivosController.text.trim() : null,
          publicoAlvo: _projetoDestinadoA ?? 'ajudantes',
          imagemUrl: imagemUrl,
          website: website,
        );
        break;

      case 'donativo':
        final donativoTipoFinal = _donativoTipo == 'Outro'
            ? _donativoTipoOutroController.text.trim()
            : (_donativoTipo ?? 'geral');

        success = await provider.createDonativo(
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim(),
          localizacao: localizacaoFinal,
          tipo: donativoTipoFinal,
          itensPrecisos: _itensPrecisosController.text.trim().isNotEmpty ? _itensPrecisosController.text.trim() : null,
          comoDoar: _comoDoarController.text.trim().isNotEmpty ? _comoDoarController.text.trim() : null,
          horarioRecepcao: _horarioRecepcaoController.text.trim().isNotEmpty ? _horarioRecepcaoController.text.trim() : null,
          contactoEmail: _emailContactoController.text.trim().isNotEmpty ? _emailContactoController.text.trim() : null,
          contactoTelefone: _telefoneContactoController.text.trim().isNotEmpty ? _telefoneContactoController.text.trim() : null,
          imagemUrl: imagemUrl,
          website: website,
        );
        break;
    }

    if (!mounted) return;

    if (success) {
      _clearForm();
      if (!mounted) return;
      final tipoLabel = '${_tipoSelecionado.substring(0, 1).toUpperCase()}${_tipoSelecionado.substring(1)}';
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Palette.green1,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.check_circle, color: Palette.green7, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                '$tipoLabel submetido com sucesso!',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'O seu conteúdo foi enviado para revisão. '
                'O administrador irá analisar e aprovar o mais brevemente possível.',
                style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.hourglass_top, color: Colors.orange.shade700, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Estado: Pendente',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (_scrollController.hasClients) {
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                      );
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.green7,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao criar conteúdo'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearForm() {
    _nomeController.clear();
    _descricaoController.clear();
    _localizacaoController.clear();
    _moradaController.clear();
    _tipoController.clear();
    _dataController.clear();
    _horaController.clear();
    _siteInscricaoController.clear();
    _categoriaController.clear();
    _dataInicioController.clear();
    _dataFimController.clear();
    _horarioController.clear();
    _duracaoController.clear();
    _vagasController.clear();
    _responsavelController.clear();
    _organizacaoController.clear();
    _emailContactoController.clear();
    _telefoneContactoController.clear();
    _requisitosController.clear();
    _beneficiosController.clear();
    _tarefasController.clear();
    _objetivosController.clear();
    _publicoAlvoController.clear();
    _precoController.clear();
    _websiteController.clear();
    _itensPrecisosController.clear();
    _comoDoarController.clear();
    _horarioRecepcaoController.clear();
    _categoriaOutroController.clear();
    _projetoCategoriaOutroController.clear();
    _eventoOutroController.clear();
    _donativoTipoOutroController.clear();
    setState(() {
      _eventoPago = false;
      _imagemSelecionada = null;
      _voluntariadoCategoria = null;
      _voluntariadoTipo = null;
      _voluntariadoExperiencia = null;
      _voluntariadoDestinadoA = null;
      _projetoCategoria = null;
      _projetoDestinadoA = null;
      _eventoCategoria = null;
      _donativoTipo = null;
    });
  }

  String _getTituloCriar() {
    switch (_tipoSelecionado) {
      case 'evento':
        return 'Criar Novo Evento';
      case 'voluntariado':
        return 'Criar Novo Voluntariado';
      case 'projeto':
        return 'Criar Novo Projeto Social';
      case 'donativo':
        return 'Criar Novo Donativo';
      default:
        return 'Criar Novo';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_getTituloCriar()),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_tipoSelecionado == 'projeto')
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'O que são Projetos Sociais?',
              onPressed: _mostrarInfoProjetos,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // === SELEÇÃO DE TIPO ===
            _buildSectionTitle('O que deseja criar?', Icons.add_circle_outline),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTipoButton('evento', 'Evento', Icons.event, Palette.green7),
                _buildTipoButton('voluntariado', 'Volunt.', Icons.volunteer_activism, Palette.green7),
                _buildTipoButton('projeto', 'Projeto', Icons.assignment, Palette.green7),
                _buildTipoButton('donativo', 'Donativo', Icons.card_giftcard, Palette.green7),
              ],
            ),
            const SizedBox(height: 24),

            // === CAMPOS COMUNS ===
            _buildSectionTitle('Informações Básicas', Icons.info_outline),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _nomeController,
              label: 'Título *',
              hint: 'Nome do $_tipoSelecionado',
              icon: Icons.title,
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _descricaoController,
              label: 'Descrição *',
              hint: 'Descreva o $_tipoSelecionado...',
              icon: Icons.description,
              maxLines: 4,
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            _buildLocationField(
              controller: _localizacaoController,
              label: _tipoSelecionado == 'donativo'
                  ? 'Localização (opcional)'
                  : 'Localização *',
              required: _tipoSelecionado != 'donativo',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _moradaController,
              label: 'Morada completa (opcional)',
              hint: 'Rua, número, código postal...',
              icon: Icons.home,
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            // === IMAGEM ===
            _buildSectionTitle('Imagem (opcional)', Icons.image),
            const SizedBox(height: 12),
            _buildImagePicker(),
            const SizedBox(height: 24),

            // === CAMPOS ESPECÍFICOS ===
            if (_tipoSelecionado == 'evento') ..._buildEventoFields(),
            if (_tipoSelecionado == 'voluntariado') ..._buildVoluntariadoFields(),
            if (_tipoSelecionado == 'projeto') ..._buildProjetoFields(),
            if (_tipoSelecionado == 'donativo') ..._buildDonativoFields(),

            // === WEBSITE (para todos os tipos) ===
            const SizedBox(height: 16),
            _buildSectionTitle('Website (opcional)', Icons.language),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _websiteController,
              label: 'Website',
              hint: 'https://www.exemplo.com',
              icon: Icons.language,
              keyboardType: TextInputType.url,
              validator: _validateUrl,
            ),

            const SizedBox(height: 32),

            // === BOTÃO CRIAR ===
            Consumer<InstitutionProvider>(
              builder: (context, provider, _) {
                final isBusy = provider.isCreating || _isUploadingImage;
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isBusy ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.green7,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isBusy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            _isUploadingImage
                                ? 'A ENVIAR IMAGEM...'
                                : 'CRIAR ${_tipoSelecionado.toUpperCase()}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Após criar, o conteúdo ficará pendente de aprovação pelo administrador.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTipoButton(String tipo, String label, IconData icon, Color color) {
    final isSelected = _tipoSelecionado == tipo;
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 32 - 24) / 4; // 32 padding + 24 spacing (3 gaps of 8)
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => setState(() => _tipoSelecionado = tipo),
      child: Container(
        width: buttonWidth,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : (theme.brightness == Brightness.dark ? Palette.darkSurfaceVariant : theme.colorScheme.surfaceContainerHighest),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.6), size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildEventoFields() {
    return [
      _buildSectionTitle('Detalhes do Evento', Icons.event),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _dataController,
              label: 'Data *',
              hint: 'AAAA-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataController),
              validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _horaController,
              label: 'Hora *',
              hint: 'HH:MM',
              icon: Icons.access_time,
              readOnly: true,
              onTap: () => _selectTime(_horaController),
              validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildDropdownField(
        label: 'Categoria',
        icon: Icons.category,
        value: _eventoCategoria,
        items: const [
          'Cultural',
          'Desportivo',
          'Social',
          'Educativo',
          'Ambiental',
          'Solidário',
          'Outro',
        ],
        onChanged: (v) => setState(() {
          _eventoCategoria = v;
          if (v != 'Outro') _eventoOutroController.clear();
        }),
      ),
      if (_eventoCategoria == 'Outro') ...[
        const SizedBox(height: 12),
        _buildTextField(
          controller: _eventoOutroController,
          label: 'Especifique a Categoria *',
          hint: 'Escreva a categoria...',
          icon: Icons.edit,
          validator: (v) => v!.isEmpty ? 'Especifique a categoria' : null,
        ),
      ],
      const SizedBox(height: 12),
      _buildTextField(
        controller: _siteInscricaoController,
        label: 'Link para Inscrição (opcional)',
        hint: 'https://...',
        icon: Icons.link,
        keyboardType: TextInputType.url,
        validator: _validateUrl,
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        title: const Text('Evento Pago'),
        subtitle: const Text('Marque se o evento tem custo'),
        value: _eventoPago,
        onChanged: (v) => setState(() => _eventoPago = v),
        activeColor: Palette.green7,
        contentPadding: EdgeInsets.zero,
      ),
      if (_eventoPago) ...[
        const SizedBox(height: 8),
        _buildTextField(
          controller: _precoController,
          label: 'Preço (€)',
          hint: '0.00',
          icon: Icons.euro,
          keyboardType: TextInputType.number,
        ),
      ],

      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _responsavelController,
        label: 'Responsável',
        hint: 'Nome do responsável',
        icon: Icons.person,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _organizacaoController,
        label: 'Organização',
        hint: 'Nome da organização',
        icon: Icons.business,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email de Contacto',
        hint: 'email@exemplo.com',
        icon: Icons.email,
        keyboardType: TextInputType.emailAddress,
        validator: (v) {
          if (v == null || v.isEmpty) return null;
          if (!v.contains('@')) return 'Email inválido';
          return null;
        },
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone de Contacto',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
      ),
    ];
  }

  List<Widget> _buildVoluntariadoFields() {
    return [
      _buildSectionTitle('Detalhes do Voluntariado', Icons.volunteer_activism),
      const SizedBox(height: 12),

      // Categoria (dropdown)
      _buildDropdownField(
        label: 'Categoria *',
        icon: Icons.category,
        value: _voluntariadoCategoria,
        items: const [
          'Apoio Social',
          'Ambiente',
          'Educação',
          'Saúde',
          'Animais',
          'Outro',
        ],
        onChanged: (v) => setState(() {
          _voluntariadoCategoria = v;
          if (v != 'Outro') _categoriaOutroController.clear();
        }),
        validator: (v) => v == null ? 'Selecione uma categoria' : null,
      ),
      // Campo manual para "Outro"
      if (_voluntariadoCategoria == 'Outro') ...[
        const SizedBox(height: 12),
        _buildTextField(
          controller: _categoriaOutroController,
          label: 'Especifique a Categoria *',
          hint: 'Escreva a categoria...',
          icon: Icons.edit,
          validator: (v) => v!.isEmpty ? 'Especifique a categoria' : null,
        ),
      ],
      const SizedBox(height: 12),

      // Tipo (Pontual / Recorrente)
      _buildDropdownField(
        label: 'Tipo *',
        icon: Icons.repeat,
        value: _voluntariadoTipo,
        items: const ['Pontual', 'Recorrente'],
        onChanged: (v) => setState(() => _voluntariadoTipo = v),
        validator: (v) => v == null ? 'Selecione o tipo' : null,
      ),
      const SizedBox(height: 12),

      // Se Pontual → mostrar Data Início + Data Fim
      if (_voluntariadoTipo == 'Pontual') ...[
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _dataInicioController,
                label: 'Data de Início *',
                hint: 'AAAA-MM-DD',
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: () => _selectDate(_dataInicioController),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: _dataFimController,
                label: 'Data de Fim',
                hint: 'AAAA-MM-DD',
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: () => _selectDate(_dataFimController),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],

      // Horário + Vagas
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _horarioController,
              label: 'Horário *',
              hint: '09:00-17:00',
              icon: Icons.access_time,
              validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _vagasController,
              label: 'Vagas',
              hint: '10',
              icon: Icons.people,
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Duração Estimada
      _buildTextField(
        controller: _duracaoController,
        label: 'Duração Estimada',
        hint: '2 horas, Meio dia...',
        icon: Icons.timer,
      ),
      const SizedBox(height: 12),

      // Destinado a (dropdown) — acima dos campos condicionais
      _buildDropdownField(
        label: 'Destinado a *',
        icon: Icons.groups,
        value: _voluntariadoDestinadoA,
        items: const ['ajudantes', 'beneficiarios'],
        itemLabels: const {
          'ajudantes': 'Quem quer ajudar (Ajudantes + Híbridos)',
          'beneficiarios': 'Quem precisa de ajuda (Beneficiários + Híbridos)',
        },
        onChanged: (v) => setState(() => _voluntariadoDestinadoA = v),
        validator: (v) => v == null ? 'Selecione o público-alvo' : null,
      ),
      Padding(
        padding: const EdgeInsets.only(left: 4, top: 4),
        child: Text(
          'Define que tipo de utilizadores podem ver este voluntariado na app',
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontStyle: FontStyle.italic),
        ),
      ),
      const SizedBox(height: 12),

      // Campos apenas para Ajudantes (não faz sentido para beneficiários)
      if (_voluntariadoDestinadoA != 'beneficiarios') ...[
        // Requisitos
        _buildTextField(
          controller: _requisitosController,
          label: 'Requisitos (opcional)',
          hint: 'Idade mínima, formação...',
          icon: Icons.checklist,
          maxLines: 2,
        ),
        const SizedBox(height: 12),

        // Benefícios
        _buildTextField(
          controller: _beneficiosController,
          label: 'Benefícios (opcional)',
          hint: 'Benefícios oferecidos aos voluntários',
          icon: Icons.card_giftcard,
          maxLines: 3,
        ),
        const SizedBox(height: 12),

        // Tarefas a Realizar
        _buildTextField(
          controller: _tarefasController,
          label: 'Tarefas a Realizar (opcional)',
          hint: 'Descrição das tarefas que o voluntário irá realizar',
          icon: Icons.task_alt,
          maxLines: 3,
        ),
        const SizedBox(height: 12),

        // Experiência Necessária (dropdown)
        _buildDropdownField(
          label: 'Experiência Necessária',
          icon: Icons.school,
          value: _voluntariadoExperiencia,
          items: const ['Nenhuma', 'Básica', 'Intermediária', 'Avançada'],
          onChanged: (v) => setState(() => _voluntariadoExperiencia = v),
        ),
        const SizedBox(height: 12),
      ],

      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _responsavelController,
        label: 'Responsável *',
        hint: 'Nome do responsável',
        icon: Icons.person,
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _organizacaoController,
        label: 'Organização *',
        hint: 'Nome da organização',
        icon: Icons.business,
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email de Contacto *',
        hint: 'email@exemplo.com',
        icon: Icons.email,
        keyboardType: TextInputType.emailAddress,
        validator: (v) {
          if (v!.isEmpty) return 'Obrigatório';
          if (!v.contains('@')) return 'Email inválido';
          return null;
        },
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone de Contacto *',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
    ];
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

  List<Widget> _buildProjetoFields() {
    return [
      Row(
        children: [
          Expanded(child: _buildSectionTitle('Detalhes do Projeto', Icons.assignment)),
          GestureDetector(
            onTap: _mostrarInfoProjetos,
            child: const Icon(
              Icons.info_outline,
              size: 20,
              color: Palette.green7,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Categoria (dropdown)
      _buildDropdownField(
        label: 'Categoria *',
        icon: Icons.category,
        value: _projetoCategoria,
        items: const [
          'Apoio Social',
          'Ambiente',
          'Educação',
          'Saúde',
          'Animais',
          'Outro',
        ],
        onChanged: (v) => setState(() {
          _projetoCategoria = v;
          if (v != 'Outro') _projetoCategoriaOutroController.clear();
        }),
        validator: (v) => v == null ? 'Selecione uma categoria' : null,
      ),
      // Campo manual para "Outro"
      if (_projetoCategoria == 'Outro') ...[
        const SizedBox(height: 12),
        _buildTextField(
          controller: _projetoCategoriaOutroController,
          label: 'Especifique a Categoria *',
          hint: 'Escreva a categoria...',
          icon: Icons.edit,
          validator: (v) => v!.isEmpty ? 'Especifique a categoria' : null,
        ),
      ],
      const SizedBox(height: 12),

      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _dataInicioController,
              label: 'Data de Início (opcional)',
              hint: 'AAAA-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataInicioController),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _dataFimController,
              label: 'Data de Fim (opcional)',
              hint: 'AAAA-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataFimController),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Destinado a (dropdown) — acima de Objetivos
      _buildDropdownField(
        label: 'Destinado a *',
        icon: Icons.groups,
        value: _projetoDestinadoA,
        items: const ['ajudantes', 'beneficiarios'],
        itemLabels: const {
          'ajudantes': 'Quem quer ajudar (Ajudantes + Híbridos)',
          'beneficiarios': 'Quem precisa de ajuda (Beneficiários + Híbridos)',
        },
        onChanged: (v) => setState(() => _projetoDestinadoA = v),
        validator: (v) => v == null ? 'Selecione o público-alvo' : null,
      ),
      Padding(
        padding: const EdgeInsets.only(left: 4, top: 4),
        child: Text(
          'Define que tipo de utilizadores podem ver este projeto na app',
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontStyle: FontStyle.italic),
        ),
      ),
      const SizedBox(height: 12),

      // Objetivos apenas para Ajudantes
      if (_projetoDestinadoA != 'beneficiarios') ...[
        _buildTextField(
          controller: _objetivosController,
          label: 'Objetivos (opcional)',
          hint: 'Quais são os objetivos do projeto?',
          icon: Icons.flag,
          maxLines: 3,
        ),
        const SizedBox(height: 12),
      ],

      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _responsavelController,
        label: 'Responsável *',
        hint: 'Nome do responsável',
        icon: Icons.person,
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _organizacaoController,
        label: 'Organização *',
        hint: 'Nome da organização',
        icon: Icons.business,
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email de Contacto *',
        hint: 'email@exemplo.com',
        icon: Icons.email,
        keyboardType: TextInputType.emailAddress,
        validator: (v) {
          if (v!.isEmpty) return 'Obrigatório';
          if (!v.contains('@')) return 'Email inválido';
          return null;
        },
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone de Contacto *',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
        validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
      ),
    ];
  }

  List<Widget> _buildDonativoFields() {
    return [
      _buildSectionTitle('Detalhes do Donativo', Icons.card_giftcard),
      const SizedBox(height: 12),
      _buildDropdownField(
        label: 'Tipo de Donativo',
        icon: Icons.category,
        value: _donativoTipo,
        items: const [
          'Roupa',
          'Alimentos',
          'Brinquedos',
          'Livros',
          'Material Escolar',
          'Eletrodomésticos',
          'Mobiliário',
          'Outro',
        ],
        onChanged: (v) => setState(() {
          _donativoTipo = v;
          if (v != 'Outro') _donativoTipoOutroController.clear();
        }),
      ),
      if (_donativoTipo == 'Outro') ...[
        const SizedBox(height: 12),
        _buildTextField(
          controller: _donativoTipoOutroController,
          label: 'Especifique o Tipo *',
          hint: 'Escreva o tipo de donativo...',
          icon: Icons.edit,
          validator: (v) => v!.isEmpty ? 'Especifique o tipo' : null,
        ),
      ],
      const SizedBox(height: 12),
      _buildTextField(
        controller: _itensPrecisosController,
        label: 'Itens Necessários',
        hint: 'Que tipos de donativos aceita?',
        icon: Icons.checklist,
        maxLines: 3,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _comoDoarController,
        label: 'Como Doar',
        hint: 'Instruções para quem quer doar...',
        icon: Icons.help_outline,
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _horarioRecepcaoController,
        label: 'Horário de Receção',
        hint: 'Seg-Sex 9h-17h, Sáb 10h-13h...',
        icon: Icons.access_time,
      ),
      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email de Contacto',
        hint: 'email@exemplo.com',
        icon: Icons.email,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone de Contacto',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
      ),
    ];
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Palette.green7, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Palette.green8,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _showImagePickerSheet,
      child: Container(
        width: double.infinity,
        height: _imagemSelecionada != null ? 200 : 120,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _imagemSelecionada != null ? Palette.green7 : (theme.brightness == Brightness.dark ? Palette.darkSurfaceVariant : theme.colorScheme.surfaceContainerHighest),
            width: _imagemSelecionada != null ? 2 : 1,
            style: _imagemSelecionada != null ? BorderStyle.solid : BorderStyle.solid,
          ),
        ),
        child: _imagemSelecionada != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      _imagemSelecionada!,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _imagemSelecionada = null),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Toque para alterar',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 40, color: theme.colorScheme.onSurface.withOpacity(0.4)),
                  const SizedBox(height: 8),
                  Text(
                    'Toque para adicionar uma imagem',
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Galeria ou Câmara',
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    Map<String, String>? itemLabels,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(
        'Selecione uma opção',
        style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface.withOpacity(0.5)),
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Palette.green1,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Palette.green7, size: 20),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: theme.brightness == Brightness.dark ? theme.cardColor : Palette.green1,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            itemLabels != null ? (itemLabels[item] ?? item) : item,
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    bool required = false,
  }) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return _zonasPorto;
        }
        return _zonasPorto.where((zona) =>
            zona.toLowerCase().contains(textEditingValue.text.toLowerCase()));
      },
      onSelected: (String selection) {
        controller.text = selection;
      },
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        // Sync with external controller
        if (controller.text.isNotEmpty && textController.text.isEmpty) {
          textController.text = controller.text;
        }
        controller.addListener(() {
          if (controller.text != textController.text) {
            textController.text = controller.text;
          }
        });
        textController.addListener(() {
          if (textController.text != controller.text) {
            controller.text = textController.text;
          }
        });

        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'Selecione ou escreva...',
            prefixIcon: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Palette.green1,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.location_on, color: Palette.green7, size: 20),
            ),
            suffixIcon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Palette.green1,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: required
              ? (v) => (v == null || v.isEmpty) ? 'Campo obrigatório' : null
              : null,
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    leading: Icon(Icons.location_on, color: Palette.green7, size: 18),
                    title: Text(option, style: const TextStyle(fontSize: 14)),
                    dense: true,
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Palette.green1,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Palette.green7, size: 20),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: validator,
    );
  }
}
