// lib/pages/institution/institution_editar_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../models/conteudo_instituicao.dart';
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

class InstitutionEditarPage extends StatefulWidget {
  final ConteudoInstituicao conteudo;

  const InstitutionEditarPage({super.key, required this.conteudo});

  @override
  State<InstitutionEditarPage> createState() => _InstitutionEditarPageState();
}

class _InstitutionEditarPageState extends State<InstitutionEditarPage> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Controllers comuns
  late TextEditingController _nomeController;
  late TextEditingController _descricaoController;
  late TextEditingController _localizacaoController;
  late TextEditingController _tipoController;

  // Controllers de Evento
  late TextEditingController _dataController;
  late TextEditingController _horaController;
  late TextEditingController _siteInscricaoController;

  // Controllers de Voluntariado
  late TextEditingController _categoriaController;
  late TextEditingController _dataInicioController;
  late TextEditingController _dataFimController;
  late TextEditingController _horarioController;
  late TextEditingController _vagasController;
  late TextEditingController _responsavelController;
  late TextEditingController _organizacaoController;
  late TextEditingController _emailContactoController;
  late TextEditingController _telefoneContactoController;
  late TextEditingController _requisitosController;

  // Controllers de Projeto
  late TextEditingController _objetivosController;
  late TextEditingController _publicoAlvoController;

  // Controllers extra (voluntariado)
  late TextEditingController _beneficiosController;
  late TextEditingController _tarefasController;
  late TextEditingController _duracaoController;

  // Controllers de Donativo
  late TextEditingController _itensPrecisosController;
  late TextEditingController _comoDoarController;
  late TextEditingController _horarioRecepcaoController;

  // Morada completa
  late TextEditingController _moradaController;

  // Website (todos os tipos)
  late TextEditingController _websiteController;

  bool _eventoPago = false;
  late TextEditingController _precoController;

  // Dropdown "Destinado a" (voluntariado + projeto)
  String? _destinadoA;

  @override
  void initState() {
    super.initState();
    final c = widget.conteudo;

    // Inicializar com valores do conteúdo
    _nomeController = TextEditingController(text: c.nome);
    _descricaoController = TextEditingController(text: c.descricao);
    _localizacaoController = TextEditingController(text: c.localizacao ?? '');
    _tipoController = TextEditingController(text: c.tipo ?? '');

    // Evento
    _dataController = TextEditingController(text: c.data ?? '');
    _horaController = TextEditingController(text: c.hora ?? '');
    _siteInscricaoController = TextEditingController(text: c.siteInscricao ?? '');
    _eventoPago = c.eventoPago ?? false;
    _precoController = TextEditingController(text: c.preco?.toString() ?? '');

    // Voluntariado
    _categoriaController = TextEditingController(text: c.categoria ?? '');
    _dataInicioController = TextEditingController(text: c.dataInicio ?? '');
    _dataFimController = TextEditingController(text: c.dataFim ?? '');
    _horarioController = TextEditingController(text: c.horario ?? '');
    _vagasController = TextEditingController(text: c.vagasDisponiveis?.toString() ?? '');
    _responsavelController = TextEditingController(text: c.responsavel ?? '');
    _organizacaoController = TextEditingController(text: c.organizacao ?? '');
    _emailContactoController = TextEditingController(text: c.contactoEmail ?? '');
    _telefoneContactoController = TextEditingController(text: c.contactoTelefone ?? '');
    _requisitosController = TextEditingController(text: c.requisitos ?? '');

    // Projeto
    _objetivosController = TextEditingController(text: c.objetivos ?? '');
    _publicoAlvoController = TextEditingController(text: c.publicoAlvo ?? '');

    // Dropdown "Destinado a" — mapear valor da BD para o valor do dropdown
    final raw = c.publicoAlvo ?? '';
    if (raw == 'ajudante' || raw == 'ajudantes') {
      _destinadoA = 'ajudantes';
    } else if (raw == 'beneficiario' || raw == 'beneficiarios') {
      _destinadoA = 'beneficiarios';
    } else {
      _destinadoA = null; // sem selecção pré-definida se for 'todos' ou vazio
    }

    // Extra voluntariado
    _beneficiosController = TextEditingController(text: c.beneficios ?? '');
    _tarefasController = TextEditingController(text: c.tarefas ?? '');
    _duracaoController = TextEditingController(text: c.duracaoEstimada ?? '');

    // Donativo
    _itensPrecisosController = TextEditingController(text: c.itensPrecisos ?? '');
    _comoDoarController = TextEditingController(text: c.comoDoar ?? '');
    _horarioRecepcaoController = TextEditingController(text: c.horarioRecepcao ?? '');

    // Morada
    _moradaController = TextEditingController();

    // Website
    _websiteController = TextEditingController(text: c.website ?? '');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nomeController.dispose();
    _descricaoController.dispose();
    _localizacaoController.dispose();
    _tipoController.dispose();
    _dataController.dispose();
    _horaController.dispose();
    _siteInscricaoController.dispose();
    _categoriaController.dispose();
    _dataInicioController.dispose();
    _dataFimController.dispose();
    _horarioController.dispose();
    _vagasController.dispose();
    _responsavelController.dispose();
    _organizacaoController.dispose();
    _emailContactoController.dispose();
    _telefoneContactoController.dispose();
    _requisitosController.dispose();
    _objetivosController.dispose();
    _publicoAlvoController.dispose();
    _precoController.dispose();
    _beneficiosController.dispose();
    _tarefasController.dispose();
    _duracaoController.dispose();
    _itensPrecisosController.dispose();
    _comoDoarController.dispose();
    _horarioRecepcaoController.dispose();
    _moradaController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    DateTime firstDate = DateTime.now().subtract(const Duration(days: 365));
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

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) {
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
    final tipoConteudo = widget.conteudo.tipoConteudo;

    Map<String, dynamic> dados = {
      'nome': _nomeController.text.trim(),
      'descricao': _descricaoController.text.trim(),
    };

    if (_localizacaoController.text.trim().isNotEmpty) {
      String loc = _localizacaoController.text.trim();
      if (_moradaController.text.trim().isNotEmpty) {
        loc = '$loc, ${_moradaController.text.trim()}';
      }
      dados['localizacao'] = loc;
    } else if (_moradaController.text.trim().isNotEmpty) {
      dados['localizacao'] = _moradaController.text.trim();
    }
    if (_websiteController.text.trim().isNotEmpty) {
      dados['website'] = _websiteController.text.trim();
    }

    // Campos específicos por tipo
    switch (tipoConteudo) {
      case 'evento':
        if (_dataController.text.trim().isNotEmpty) {
          dados['data'] = _dataController.text.trim();
        }
        if (_horaController.text.trim().isNotEmpty) {
          dados['hora'] = _horaController.text.trim();
        }
        if (_siteInscricaoController.text.trim().isNotEmpty) {
          dados['site_inscricao'] = _siteInscricaoController.text.trim();
        }
        dados['evento_pago'] = _eventoPago ? 1 : 0;
        if (_eventoPago && _precoController.text.isNotEmpty) {
          dados['preco'] = double.tryParse(_precoController.text) ?? 0;
        }
        dados['responsavel'] = _responsavelController.text.trim();
        dados['organizacao'] = _organizacaoController.text.trim();
        dados['contacto_email'] = _emailContactoController.text.trim();
        dados['contacto_telefone'] = _telefoneContactoController.text.trim();
        break;

      case 'voluntariado':
        if (_categoriaController.text.trim().isNotEmpty) {
          dados['categoria'] = _categoriaController.text.trim();
        }
        if (_tipoController.text.trim().isNotEmpty) {
          dados['tipo'] = _tipoController.text.trim();
        }
        if (_dataInicioController.text.trim().isNotEmpty) {
          dados['data_inicio'] = _dataInicioController.text.trim();
        }
        if (_dataFimController.text.trim().isNotEmpty) {
          dados['data_fim'] = _dataFimController.text.trim();
        }
        if (_horarioController.text.trim().isNotEmpty) {
          dados['horario'] = _horarioController.text.trim();
        }
        if (_duracaoController.text.trim().isNotEmpty) {
          dados['duracao_estimada'] = _duracaoController.text.trim();
        }
        if (_vagasController.text.trim().isNotEmpty) {
          dados['vagas_disponiveis'] = int.tryParse(_vagasController.text) ?? 0;
          dados['vagas_totais'] = int.tryParse(_vagasController.text) ?? 0;
        }
        if (_responsavelController.text.trim().isNotEmpty) {
          dados['responsavel'] = _responsavelController.text.trim();
        }
        if (_organizacaoController.text.trim().isNotEmpty) {
          dados['organizacao'] = _organizacaoController.text.trim();
        }
        if (_emailContactoController.text.trim().isNotEmpty) {
          dados['contacto_email'] = _emailContactoController.text.trim();
        }
        if (_telefoneContactoController.text.trim().isNotEmpty) {
          dados['contacto_telefone'] = _telefoneContactoController.text.trim();
        }
        if (_requisitosController.text.trim().isNotEmpty) {
          dados['requisitos'] = _requisitosController.text.trim();
        }
        if (_beneficiosController.text.trim().isNotEmpty) {
          dados['beneficios'] = _beneficiosController.text.trim();
        }
        if (_tarefasController.text.trim().isNotEmpty) {
          dados['tarefas'] = _tarefasController.text.trim();
        }
        if (_destinadoA != null) {
          dados['publico_alvo'] = _destinadoA;
        }
        break;

      case 'projeto':
        if (_dataInicioController.text.trim().isNotEmpty) {
          dados['data_inicio'] = _dataInicioController.text.trim();
        }
        if (_dataFimController.text.trim().isNotEmpty) {
          dados['data_fim'] = _dataFimController.text.trim();
        }
        if (_responsavelController.text.trim().isNotEmpty) {
          dados['responsavel'] = _responsavelController.text.trim();
        }
        if (_organizacaoController.text.trim().isNotEmpty) {
          dados['organizacao'] = _organizacaoController.text.trim();
        }
        if (_emailContactoController.text.trim().isNotEmpty) {
          dados['contacto_email'] = _emailContactoController.text.trim();
        }
        if (_telefoneContactoController.text.trim().isNotEmpty) {
          dados['contacto_telefone'] = _telefoneContactoController.text.trim();
        }
        if (_objetivosController.text.trim().isNotEmpty) {
          dados['objetivos'] = _objetivosController.text.trim();
        }
        if (_destinadoA != null) {
          dados['publico_alvo'] = _destinadoA;
        }
        if (_tipoController.text.trim().isNotEmpty) {
          dados['tipo'] = _tipoController.text.trim();
        }
        break;

      case 'donativo':
        if (_tipoController.text.trim().isNotEmpty) {
          dados['tipo'] = _tipoController.text.trim();
        }
        if (_itensPrecisosController.text.trim().isNotEmpty) {
          dados['itens_precisos'] = _itensPrecisosController.text.trim();
        }
        if (_comoDoarController.text.trim().isNotEmpty) {
          dados['como_doar'] = _comoDoarController.text.trim();
        }
        if (_horarioRecepcaoController.text.trim().isNotEmpty) {
          dados['horario_recepcao'] = _horarioRecepcaoController.text.trim();
        }
        if (_emailContactoController.text.trim().isNotEmpty) {
          dados['contacto_email'] = _emailContactoController.text.trim();
        }
        if (_telefoneContactoController.text.trim().isNotEmpty) {
          dados['contacto_telefone'] = _telefoneContactoController.text.trim();
        }
        break;
    }

    final success = await provider.updateConteudo(
      tipoConteudo: tipoConteudo,
      conteudoId: widget.conteudo.id,
      dados: dados,
    );

    if (!mounted) return;

    if (success) {
      if (!mounted) return;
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
                  'Alterações guardadas com sucesso!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'As suas alterações foram guardadas e o conteúdo foi enviado para nova aprovação do administrador.',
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
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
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
          ),
        ),
      );
      if (mounted) Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao atualizar'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoConteudo = widget.conteudo.tipoConteudo;

    Color tipoColor;
    IconData tipoIcon;

    switch (tipoConteudo) {
      case 'evento':
        tipoColor = Palette.green7;
        tipoIcon = Icons.event;
        break;
      case 'voluntariado':
        tipoColor = Palette.green5;
        tipoIcon = Icons.volunteer_activism;
        break;
      case 'donativo':
        tipoColor = Palette.green6;
        tipoIcon = Icons.card_giftcard;
        break;
      default: // projeto
        tipoColor = Palette.green8;
        tipoIcon = Icons.assignment;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Editar ${widget.conteudo.tipoConteudoLabel}'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(),
            tooltip: 'Eliminar',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Header com tipo
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tipoColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tipoColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(tipoIcon, color: tipoColor, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.conteudo.tipoConteudoLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tipoColor,
                          ),
                        ),
                        Text(
                          'Status: ${widget.conteudo.statusLabel}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (widget.conteudo.isRejeitado && widget.conteudo.mensagemAdmin != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.red[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Motivo da rejeição: ${widget.conteudo.mensagemAdmin}',
                        style: TextStyle(color: Colors.red[700], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Campos comuns
            _buildSectionTitle('Informações Básicas', Icons.info_outline),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _nomeController,
              label: 'Título *',
              hint: 'Nome',
              icon: Icons.title,
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _descricaoController,
              label: 'Descrição *',
              hint: 'Descrição',
              icon: Icons.description,
              maxLines: 4,
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            _buildLocationField(
              controller: _localizacaoController,
              label: 'Localização',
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

            // Campos específicos
            if (tipoConteudo == 'evento') ..._buildEventoFields(),
            if (tipoConteudo == 'voluntariado') ..._buildVoluntariadoFields(),
            if (tipoConteudo == 'projeto') ..._buildProjetoFields(),
            if (tipoConteudo == 'donativo') ..._buildDonativoFields(),

            // Website (todos os tipos)
            const SizedBox(height: 16),
            _buildSectionTitle('Website (opcional)', Icons.language),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _websiteController,
              label: 'Website',
              hint: 'https://www.exemplo.com',
              icon: Icons.language,
              validator: _validateUrl,
            ),

            const SizedBox(height: 32),

            // Botão atualizar
            Consumer<InstitutionProvider>(
              builder: (context, provider, _) {
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: provider.isUpdating ? null : _handleUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.green7,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: provider.isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'GUARDAR ALTERAÇÕES',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Após editar, o conteúdo voltará ao estado "Pendente" para nova aprovação.',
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

  List<Widget> _buildEventoFields() {
    return [
      _buildSectionTitle('Detalhes do Evento', Icons.event),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _dataController,
              label: 'Data',
              hint: 'YYYY-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataController),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _horaController,
              label: 'Hora',
              hint: 'HH:MM',
              icon: Icons.access_time,
              readOnly: true,
              onTap: () => _selectTime(_horaController),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _siteInscricaoController,
        label: 'Link para Inscrição',
        hint: 'https://...',
        icon: Icons.link,
        validator: _validateUrl,
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        title: const Text('Evento Pago'),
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
      _buildTextField(
        controller: _categoriaController,
        label: 'Categoria',
        hint: 'Ambiente, Apoio Social...',
        icon: Icons.category,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _tipoController,
        label: 'Tipo (Pontual / Recorrente)',
        hint: 'Pontual',
        icon: Icons.repeat,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _dataInicioController,
              label: 'Data Início',
              hint: 'YYYY-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataInicioController),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _dataFimController,
              label: 'Data Fim',
              hint: 'YYYY-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataFimController),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _horarioController,
              label: 'Horário',
              hint: '09:00-17:00',
              icon: Icons.access_time,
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
      _buildTextField(
        controller: _duracaoController,
        label: 'Duração Estimada',
        hint: '2 horas, Meio dia...',
        icon: Icons.timer,
      ),
      const SizedBox(height: 12),
      _buildDestinadoADropdown(),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _requisitosController,
        label: 'Requisitos',
        hint: 'Idade mínima, formação...',
        icon: Icons.checklist,
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _beneficiosController,
        label: 'Benefícios',
        hint: 'Benefícios para os voluntários...',
        icon: Icons.card_giftcard,
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _tarefasController,
        label: 'Tarefas a Realizar',
        hint: 'Descrição das tarefas...',
        icon: Icons.task_alt,
        maxLines: 3,
      ),
      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _responsavelController,
        label: 'Responsável',
        hint: 'Nome',
        icon: Icons.person,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _organizacaoController,
        label: 'Organização',
        hint: 'Nome',
        icon: Icons.business,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email',
        hint: 'email@exemplo.com',
        icon: Icons.email,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
      ),
    ];
  }

  List<Widget> _buildDonativoFields() {
    return [
      _buildSectionTitle('Detalhes do Donativo', Icons.card_giftcard),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _tipoController,
        label: 'Tipo de Donativo',
        hint: 'Roupa, Alimentos, Brinquedos...',
        icon: Icons.category,
      ),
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
        hint: 'Seg-Sex 9h-17h...',
        icon: Icons.access_time,
      ),
      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email',
        hint: 'email@exemplo.com',
        icon: Icons.email,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
      ),
    ];
  }

  List<Widget> _buildProjetoFields() {
    return [
      _buildSectionTitle('Detalhes do Projeto', Icons.assignment),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _dataInicioController,
              label: 'Data Início',
              hint: 'YYYY-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataInicioController),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _dataFimController,
              label: 'Data Fim',
              hint: 'YYYY-MM-DD',
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () => _selectDate(_dataFimController),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _objetivosController,
        label: 'Objetivos',
        hint: 'Objetivos do projeto',
        icon: Icons.flag,
        maxLines: 2,
      ),
      const SizedBox(height: 12),
      _buildDestinadoADropdown(),
      const SizedBox(height: 16),
      _buildSectionTitle('Contacto', Icons.contact_phone),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _responsavelController,
        label: 'Responsável',
        hint: 'Nome',
        icon: Icons.person,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _organizacaoController,
        label: 'Organização',
        hint: 'Nome',
        icon: Icons.business,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _emailContactoController,
        label: 'Email',
        hint: 'email@exemplo.com',
        icon: Icons.email,
      ),
      const SizedBox(height: 12),
      _buildTextField(
        controller: _telefoneContactoController,
        label: 'Telefone',
        hint: '912345678',
        icon: Icons.phone,
        keyboardType: TextInputType.phone,
        maxLength: 13,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
      ),
    ];
  }

  Widget _buildDestinadoADropdown() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _destinadoA,
          decoration: InputDecoration(
            labelText: 'Destinado a',
            prefixIcon: const Icon(Icons.groups, color: Palette.green7),
            filled: true,
            fillColor: isDark ? Palette.darkSurface : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Palette.green7),
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: 'ajudantes',
              child: Text('Quem quer ajudar (Ajudantes + Híbridos)'),
            ),
            DropdownMenuItem(
              value: 'beneficiarios',
              child: Text('Quem precisa de ajuda (Beneficiários + Híbridos)'),
            ),
          ],
          onChanged: (v) => setState(() => _destinadoA = v),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Text(
            'Define que tipo de utilizadores podem ver este conteúdo na app',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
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
          ),
        ),
      ],
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    bool required = false,
  }) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: controller.text),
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
            fillColor: Theme.of(context).cardColor,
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
      ),
      validator: validator,
    );
  }

  void _showDeleteDialog() {
    final provider = Provider.of<InstitutionProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) {
        final motivoController = TextEditingController();
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red[700]),
              const SizedBox(width: 8),
              const Text('Eliminar'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tem a certeza que deseja eliminar "${widget.conteudo.nome}"?\n\nEsta ação não pode ser desfeita.',
              ),
              const SizedBox(height: 16),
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
                  tipoConteudo: widget.conteudo.tipoConteudo,
                  conteudoId: widget.conteudo.id,
                  motivo: motivoController.text.trim(),
                );
                if (mounted) {
                  if (success) {
                    await showDialog(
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
                    if (mounted) Navigator.pop(context);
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
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
