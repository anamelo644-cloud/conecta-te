// lib/pages/voluntariado_detalhes_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/voluntariado.dart';
import '../providers/app_provider.dart';
import '../providers/favoritos_provider.dart';
import '../services/participacao_service.dart';
import '../main.dart';
import '../utils/color_generator.dart';

class VoluntariadoDetalhesPage extends StatefulWidget {
  final Voluntariado voluntariado;

  const VoluntariadoDetalhesPage({Key? key, required this.voluntariado})
      : super(key: key);

  @override
  State<VoluntariadoDetalhesPage> createState() =>
      _VoluntariadoDetalhesPageState();
}

class _VoluntariadoDetalhesPageState extends State<VoluntariadoDetalhesPage>
    with RouteAware {
  bool _showForm = false;
  OverlayEntry? _hintEntry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowHint());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  void _maybeShowHint() async {
    final favs = context.read<FavoritosProvider>();
    if (favs.bookmarkHintShown) return;
    await favs.markBookmarkHintShown();
    if (!mounted) return;
    _showHintOverlay();
  }

  void _showHintOverlay() {
    _hintEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(context).padding.top + kToolbarHeight,
        right: 8,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: _removeHint,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.arrow_drop_up, color: Colors.black87, size: 28),
                ),
                Container(
                  constraints: const BoxConstraints(maxWidth: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Toca aqui para guardar\nnos Favoritos',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_hintEntry!);
    Future.delayed(const Duration(milliseconds: 3500), _removeHint);
  }

  void _removeHint() {
    _hintEntry?.remove();
    _hintEntry = null;
  }

  bool get _canParticipate {
    final tipo = context.read<AppProvider>().currentUser?.tipo ?? '';
    return tipo == 'ajudante' || tipo == 'hibrido';
  }

  // Form state
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _imagePicker = ImagePicker();
  DateTime? _dataParticipacao;
  File? _fotoSelecionada;
  bool _isSubmitting = false;

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _removeHint();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _selecionarFoto(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() => _fotoSelecionada = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao selecionar foto: $e')),
        );
      }
    }
  }

  void _mostrarOpcoesCamera() {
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
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.camera_alt, color: Palette.green7),
                ),
                title: const Text('Tirar Foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  _selecionarFoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.photo_library, color: Palette.green7),
                ),
                title: const Text('Escolher da Galeria'),
                onTap: () {
                  Navigator.pop(ctx);
                  _selecionarFoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selecionarData() async {
    final hoje = DateTime.now();
    final data = await showDatePicker(
      context: context,
      initialDate: hoje,
      firstDate: DateTime(2020),
      lastDate: hoje,
      locale: const Locale('pt', 'PT'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Palette.green7,
              onPrimary: Colors.white,
              surface: Theme.of(context).colorScheme.surface,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (data != null) {
      setState(() => _dataParticipacao = data);
    }
  }

  Future<void> _submeterParticipacao() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dataParticipacao == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de participação')),
      );
      return;
    }

    if (_fotoSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione uma foto comprovativa')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final provider = Provider.of<AppProvider>(context, listen: false);
    final userId = provider.currentUser?.id;

    if (userId == null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro: Utilizador não autenticado')),
      );
      return;
    }

    final dataFormatada =
        '${_dataParticipacao!.year}-${_dataParticipacao!.month.toString().padLeft(2, '0')}-${_dataParticipacao!.day.toString().padLeft(2, '0')}';

    final response = await ParticipacaoService().submitParticipacao(
      idUtilizador: userId,
      tipo: 'voluntariado',
      idAtividade: widget.voluntariado.id,
      nomeAtividade: widget.voluntariado.nome,
      dataParticipacao: dataFormatada,
      descricaoAtividade: _descricaoController.text.trim(),
      foto: _fotoSelecionada!,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (response.success) {
      setState(() {
        _showForm = false;
        _descricaoController.clear();
        _dataParticipacao = null;
        _fotoSelecionada = null;
      });
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Palette.green3,
                  child: Icon(Icons.check_circle, color: Palette.green7, size: 40),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Participação submetida!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.voluntariado.publicadoPor == 'Administração'
                      ? 'A sua participação foi enviada com sucesso.\nAguarde a aprovação do administrador.'
                      : 'A sua participação foi enviada com sucesso.\nAguarde a aprovação da instituição ${widget.voluntariado.publicadoPor}.',
                  style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.green7,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.bold)),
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
          content: Text(response.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Voluntariado'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        actions: [
          Consumer<FavoritosProvider>(
            builder: (context, favs, _) {
              final isFav = favs.isFavorito('voluntariado', widget.voluntariado.id);
              return IconButton(
                icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border),
                color: Colors.white,
                onPressed: () => favs.toggle(
                  tipo: 'voluntariado',
                  id: widget.voluntariado.id,
                  json: widget.voluntariado.toJson(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com imagem de fundo
            _buildHeader(context),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    widget.voluntariado.nome,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Organização
                  if (widget.voluntariado.organizacao.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.business,
                            size: 18, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.voluntariado.organizacao,
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Info Cards
                  _buildInfoCards(),

                  const SizedBox(height: 24),

                  // Descrição
                  const Text(
                    'Sobre este voluntariado',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.voluntariado.descricao,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tarefas
                  if (widget.voluntariado.tarefas.isNotEmpty) ...[
                    _buildSection('Tarefas a realizar',
                        widget.voluntariado.tarefas, Icons.checklist),
                    const SizedBox(height: 20),
                  ],

                  // Requisitos
                  if (widget.voluntariado.requisitos.isNotEmpty) ...[
                    _buildSection('Requisitos', widget.voluntariado.requisitos,
                        Icons.info_outline),
                    const SizedBox(height: 20),
                  ],

                  // Benefícios
                  if (widget.voluntariado.beneficios.isNotEmpty) ...[
                    _buildSection('Benefícios', widget.voluntariado.beneficios,
                        Icons.star_outline),
                    const SizedBox(height: 20),
                  ],

                  // Contacto
                  if (widget.voluntariado.contactoEmail.isNotEmpty) ...[
                    _buildContactCard(context),
                    const SizedBox(height: 30),
                  ],

                  // Botão Adicionar Participação (só para Ajudante e Híbrido)
                  if (_canParticipate && !_showForm) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() {
                          _showForm = true;
                          _descricaoController.clear();
                          _dataParticipacao = null;
                          _fotoSelecionada = null;
                        }),
                        icon: const Icon(Icons.add_task),
                        label: const Text(
                          'Adicionar Participação',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Palette.green7,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // Formulário de participação inline
                  if (_canParticipate && _showForm) ...[
                    const SizedBox(height: 10),
                    _buildParticipacaoForm(),
                  ],

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipacaoForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green3),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.add_task, color: Palette.green7, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Submeter Participação',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => setState(() {
                    _showForm = false;
                    _descricaoController.clear();
                    _dataParticipacao = null;
                    _fotoSelecionada = null;
                  }),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Data de participação
            const Text('Data de Participação',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _selecionarData,
              child: InputDecorator(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                  ),
                  suffixIcon: const Icon(Icons.calendar_today),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                child: Text(
                  _dataParticipacao == null
                      ? 'Selecione a data'
                      : _formatDate(_dataParticipacao!),
                  style: TextStyle(
                    color:
                        _dataParticipacao == null ? Colors.grey : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Descrição
            const Text('O que fez no local?',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descricaoController,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Palette.green7, width: 2),
                ),
                hintText: 'Descreva o que fez durante a atividade...',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Descreva o que fez';
                }
                if (value.trim().length < 20) {
                  return 'Descrição muito curta (mínimo 20 caracteres)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Foto
            const Text('Foto Comprovativa',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _mostrarOpcoesCamera,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                ),
                child: _fotoSelecionada == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 48, color: Colors.grey),
                          SizedBox(height: 6),
                          Text('Toque para adicionar foto',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.file(_fotoSelecionada!,
                                fit: BoxFit.contain),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _fotoSelecionada = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close,
                                    color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Botão submeter
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submeterParticipacao,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.green7,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Submeter Participação',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.voluntariado.publicadoPor == 'Administração'
                  ? 'Nota: A sua participação será analisada por um administrador antes dos pontos serem atribuídos.'
                  : 'Nota: A sua participação será analisada pela instituição ${widget.voluntariado.publicadoPor} antes dos pontos serem atribuídos.',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: widget.voluntariado.imagemUrl == null ||
                widget.voluntariado.imagemUrl!.isEmpty
            ? LinearGradient(
                colors: [Palette.green7, Palette.green5],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: widget.voluntariado.imagemUrl != null &&
                widget.voluntariado.imagemUrl!.isNotEmpty
            ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300)
            : null,
      ),
      child: Stack(
        children: [
          if (widget.voluntariado.imagemUrl != null &&
              widget.voluntariado.imagemUrl!.isNotEmpty)
            Positioned.fill(
              child: Image.network(
                widget.voluntariado.imagemUrl!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Palette.green7, Palette.green5],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.volunteer_activism,
                        size: 80,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            )
          else
            Center(
              child: Icon(
                Icons.volunteer_activism,
                size: 80,
                color: Colors.white.withOpacity(0.3),
              ),
            ),

          if (widget.voluntariado.imagemUrl != null &&
              widget.voluntariado.imagemUrl!.isNotEmpty)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (widget.voluntariado.tipo.isNotEmpty)
                  _buildBadge(ColorGenerator.formatarTexto(widget.voluntariado.tipo), Icons.category),
                if (widget.voluntariado.categoria.isNotEmpty)
                  _buildBadge(ColorGenerator.formatarTexto(widget.voluntariado.categoria), Icons.label),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Palette.green7),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: Palette.green7,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildInfoCard(
              Icons.calendar_today,
              'Data',
              widget.voluntariado.dataInicio != null
                  ? _formatDate(widget.voluntariado.dataInicio!)
                  : 'Contínuo',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCard(
              Icons.location_on,
              'Local',
              widget.voluntariado.localizacao.isNotEmpty
                  ? widget.voluntariado.localizacao
                  : 'A definir',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green3),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Palette.green7, size: 28),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: Palette.green7),
            const SizedBox(width: 8),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(content,
              style: const TextStyle(fontSize: 14, height: 1.6)),
        ),
      ],
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.email, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Contacto',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () async {
                    final uri = Uri(
                        scheme: 'mailto',
                        path: widget.voluntariado.contactoEmail);
                    try {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Nenhuma app de email encontrada')),
                        );
                      }
                    }
                  },
                  onLongPress: () {
                    Clipboard.setData(
                        ClipboardData(text: widget.voluntariado.contactoEmail));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Email copiado!')),
                    );
                  },
                  child: Text(
                    widget.voluntariado.contactoEmail,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700],
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
