// lib/pages/reporte_page.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../main.dart';
import '../services/api_config.dart';
import '../services/auth_service.dart';
import '../services/institution_service.dart';
import '../services/foto_service.dart';

class ReportePage extends StatefulWidget {
  final bool isInstitution;
  const ReportePage({super.key, this.isInstitution = false});

  @override
  State<ReportePage> createState() => _ReportePageState();
}

class _ReportePageState extends State<ReportePage> {
  final _formKey = GlobalKey<FormState>();

  String _tipo = 'conteudo_inapropriado';
  final _descricaoController = TextEditingController();

  bool _isLoading = false;
  File? _imagemSelecionada;

  static const _tipos = [
    {
      'value': 'conteudo_inapropriado',
      'label': 'Conteúdo\ninapropriado',
      'icon': Icons.report_outlined
    },
    {
      'value': 'erro',
      'label': 'Erro na\naplicação',
      'icon': Icons.bug_report_outlined
    },
    {
      'value': 'outro',
      'label': 'Outro\nproblema',
      'icon': Icons.help_outline
    },
  ];

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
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
                'Adicionar Imagem',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.photo_library, color: Palette.green7),
                ),
                title: const Text('Galeria'),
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
                title: const Text('Tirar foto'),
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
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    child: const Icon(Icons.delete, color: Colors.red),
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Upload image if selected
      String? imagemUrl;
      if (_imagemSelecionada != null) {
        imagemUrl = await FotoService.uploadContentImage(_imagemSelecionada!);
        if (!mounted) return;
        if (imagemUrl == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erro ao enviar imagem. Tente novamente.'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      final token = widget.isInstitution
          ? InstitutionService().authToken
          : AuthService().authToken;
      final response = await http
          .post(
            Uri.parse(ApiConfig.criarReporte),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'tipo': _tipo,
              'descricao': _descricaoController.text.trim(),
              if (imagemUrl != null) 'imagem_url': imagemUrl,
            }),
          )
          .timeout(ApiConfig.connectionTimeout);

      if (!mounted) return;

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 && body['success'] == true) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Palette.green3,
                    child: Icon(Icons.check_circle,
                        color: Palette.green7, size: 40),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Reporte enviado!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Obrigado por reportar.\nA equipa irá analisar a situação o mais brevemente possível.',
                    style: TextStyle(
                        fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), height: 1.5),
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
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Entendido',
                          style: TextStyle(fontWeight: FontWeight.bold)),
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
              content: Text(body['message'] ?? 'Erro ao enviar reporte.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro de ligação. Tente novamente.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Problema'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 20,
          bottom: MediaQuery.of(context).padding.bottom + 32,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabeçalho informativo
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green3,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: Palette.green7, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Encontraste um problema ou conteúdo inapropriado? Reporta-nos para podermos melhorar a experiência de todos.',
                        style: TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Tipo de reporte
              Text('Tipo de reporte',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Palette.green7)),
              const SizedBox(height: 10),
              Row(
                children: _tipos.map((t) {
                  final isSelected = _tipo == t['value'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _tipo = t['value'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? Palette.green7 : Theme.of(context).cardColor,
                            border: Border.all(
                              color: isSelected
                                  ? Palette.green7
                                  : (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                t['icon'] as IconData,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                size: 22,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t['label'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 22),

              // Descrição
              _buildLabel('Descrição *'),
              TextFormField(
                controller: _descricaoController,
                decoration:
                    _inputDecoration('Descreve o problema com o máximo de detalhe possível...'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo obrigatório'
                    : null,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 22),

              // Imagem (opcional)
              _buildLabel('Imagem (opcional)'),
              GestureDetector(
                onTap: _showImagePickerSheet,
                child: Container(
                  width: double.infinity,
                  height: _imagemSelecionada != null ? 180 : 100,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _imagemSelecionada != null
                          ? Palette.green7
                          : (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300),
                      width: _imagemSelecionada != null ? 2 : 1,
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
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _imagemSelecionada = null),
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
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 32, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                            const SizedBox(height: 6),
                            Text(
                              'Toque para adicionar uma imagem',
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 13),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 32),

              // Botao submeter
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.green7,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Enviar Reporte',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: TextStyle(fontWeight: FontWeight.w600, color: Palette.green7)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 14),
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceSoft : Theme.of(context).colorScheme.surfaceContainerHighest,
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
        borderSide: BorderSide(color: Palette.green7, width: 2),
      ),
    );
  }
}
