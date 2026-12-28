// lib/pages/submeter_participacao_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../main.dart';
import '../services/participacao_service.dart';
import '../models/voluntariado.dart';
import '../models/projeto.dart';

class SubmeterParticipacaoPage extends StatefulWidget {
  const SubmeterParticipacaoPage({super.key});

  @override
  _SubmeterParticipacaoPageState createState() => _SubmeterParticipacaoPageState();
}

class _SubmeterParticipacaoPageState extends State<SubmeterParticipacaoPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = ParticipacaoService();

  String _tipoSelecionado = 'voluntariado';
  String? _nomeAtividade;
  int? _idAtividade;
  DateTime? _dataParticipacao;
  final _descricaoController = TextEditingController();
  File? _fotoSelecionada;

  bool _isSubmitting = false;

  final _imagePicker = ImagePicker();

  List<Voluntariado> _voluntariados = [];
  List<Projeto> _projetos = [];

  @override
  void initState() {
    super.initState();
    _carregarAtividades();
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  void _carregarAtividades() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    _voluntariados = provider.voluntariados;
    _projetos = provider.projetos;
  }

  Future<void> _selecionarFoto(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          _fotoSelecionada = File(pickedFile.path);
        });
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
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tirar Foto'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarFoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Escolher da Galeria'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarFoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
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
    );

    if (data != null) {
      setState(() {
        _dataParticipacao = data;
      });
    }
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  Future<void> _submeterParticipacao() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idAtividade == null || _nomeAtividade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma atividade')),
      );
      return;
    }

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

    setState(() {
      _isSubmitting = true;
    });

    final provider = Provider.of<AppProvider>(context, listen: false);
    final userId = provider.currentUser?.id;

    if (userId == null) {
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro: Utilizador não autenticado')),
      );
      return;
    }

    final dataFormatada = '${_dataParticipacao!.year}-${_dataParticipacao!.month.toString().padLeft(2, '0')}-${_dataParticipacao!.day.toString().padLeft(2, '0')}';

    final response = await _service.submitParticipacao(
      idUtilizador: userId,
      tipo: _tipoSelecionado,
      idAtividade: _idAtividade!,
      nomeAtividade: _nomeAtividade!,
      dataParticipacao: dataFormatada,
      descricaoAtividade: _descricaoController.text.trim(),
      foto: _fotoSelecionada!,
    );

    setState(() {
      _isSubmitting = false;
    });

    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Retornar true para recarregar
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
    final atividadesDisponiveis = _tipoSelecionado == 'voluntariado'
        ? _voluntariados.map((v) => {'id': v.id, 'nome': v.nome}).toList()
        : _projetos.map((p) => {'id': p.id, 'nome': p.nome}).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submeter Participação'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
      ),
      body: _isSubmitting
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('A submeter participação...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tipo
                    const Text(
                      'Tipo de Atividade',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            value: 'voluntariado',
                            groupValue: _tipoSelecionado,
                            onChanged: (value) {
                              setState(() {
                                _tipoSelecionado = value!;
                                _idAtividade = null;
                                _nomeAtividade = null;
                              });
                            },
                            title: const Text('Voluntariado'),
                            activeColor: Palette.green7,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            value: 'projeto',
                            groupValue: _tipoSelecionado,
                            onChanged: (value) {
                              setState(() {
                                _tipoSelecionado = value!;
                                _idAtividade = null;
                                _nomeAtividade = null;
                              });
                            },
                            title: const Text('Projeto Social'),
                            activeColor: Palette.green7,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Seleção da atividade
                    const Text(
                      'Selecione a Atividade',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _idAtividade,
                      dropdownColor: Theme.of(context).brightness == Brightness.dark
                          ? Palette.darkSurface
                          : Colors.white,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Palette.darkSurfaceVariant
                            : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        hintText: 'Escolha uma atividade',
                      ),
                      items: atividadesDisponiveis.map((ativ) {
                        return DropdownMenuItem<int>(
                          value: ativ['id'] as int,
                          child: Text(ativ['nome'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _idAtividade = value;
                          _nomeAtividade = atividadesDisponiveis
                              .firstWhere((a) => a['id'] == value)['nome'] as String;
                        });
                      },
                      validator: (value) {
                        if (value == null) return 'Selecione uma atividade';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Data de participação
                    const Text(
                      'Data de Participação',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _selecionarData,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _dataParticipacao == null
                              ? 'Selecione a data'
                              : _formatarData(_dataParticipacao!),
                          style: TextStyle(
                            color: _dataParticipacao == null
                                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Descrição
                    const Text(
                      'O que fez no local?',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descricaoController,
                      maxLines: 5,
                      maxLength: 500,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Palette.darkSurfaceVariant
                            : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(height: 24),

                    // Foto
                    const Text(
                      'Foto Comprovativa',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _mostrarOpcoesCamera,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
                        ),
                        child: _fotoSelecionada == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                                  const SizedBox(height: 8),
                                  const Text('Toque para adicionar foto'),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _fotoSelecionada!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                      ),
                    ),
                    if (_fotoSelecionada != null) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: _mostrarOpcoesCamera,
                          icon: const Icon(Icons.edit),
                          label: const Text('Alterar Foto'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),

                    // Botão Submeter
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submeterParticipacao,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Palette.green7,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Submeter Participação',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nota: A sua participação será analisada por um administrador antes dos pontos serem atribuídos.',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}