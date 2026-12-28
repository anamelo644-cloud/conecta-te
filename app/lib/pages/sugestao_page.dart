// lib/pages/sugestao_page.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../main.dart';
import '../services/api_config.dart';
import '../services/auth_service.dart';
import '../services/foto_service.dart';

class SugestaoPage extends StatefulWidget {
  const SugestaoPage({super.key});

  @override
  State<SugestaoPage> createState() => _SugestaoPageState();
}

class _SugestaoPageState extends State<SugestaoPage> {
  final _formKey = GlobalKey<FormState>();

  String _tipo = 'voluntariado';
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _localizacaoController = TextEditingController();
  final _websiteController = TextEditingController();

  File? _imagemFile;
  String? _imagemUrl;
  bool _isLoading = false;

  static const _tipos = [
    {
      'value': 'voluntariado',
      'label': 'Voluntariado',
      'icon': Icons.volunteer_activism
    },
    {'value': 'projeto', 'label': 'Projeto Social', 'icon': Icons.work_outline},
    {
      'value': 'donativo',
      'label': 'Donativo',
      'icon': Icons.card_giftcard_outlined
    },
  ];

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _localizacaoController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 75);
    if (picked == null || !mounted) return;

    setState(() => _imagemFile = File(picked.path));
  }

  void _removeImage() {
    setState(() {
      _imagemFile = null;
      _imagemUrl = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Upload da imagem, se existir
      if (_imagemFile != null) {
        _imagemUrl = await FotoService.uploadContentImage(_imagemFile!);
      }

      final token = AuthService().authToken;
      final response = await http
          .post(
            Uri.parse(ApiConfig.criarSugestao),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'tipo': _tipo,
              'nome': _nomeController.text.trim(),
              'descricao': _descricaoController.text.trim(),
              if (_localizacaoController.text.trim().isNotEmpty)
                'localizacao': _localizacaoController.text.trim(),
              if (_websiteController.text.trim().isNotEmpty)
                'website': _websiteController.text.trim(),
              if (_imagemUrl != null) 'imagem_url': _imagemUrl,
            }),
          )
          .timeout(ApiConfig.connectionTimeout);

      if (!mounted) return;

      final body = jsonDecode(response.body);

      if (response.statusCode == 201 && body['success'] == true) {
        // Mostrar diálogo de sucesso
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
                    'Sugestão enviada!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Obrigado pela tua contribuição!\nÉ assim que nos ajudas a chegar a mais pessoas.',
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
              content: Text(body['message'] ?? 'Erro ao enviar sugestão.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro de ligação. Tenta novamente.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sugerir Local'),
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
                    Icon(Icons.lightbulb, color: Palette.green7, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Conheces um local na área metropolitana do Porto que ainda não está na app? Partilha connosco e ajuda-nos a chegar a mais pessoas!',
                        style: TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Tipo de sugestão
              Text('Tipo',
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

              // Nome
              _buildLabel('Nome *'),
              TextFormField(
                controller: _nomeController,
                decoration: _inputDecoration('Ex: Banco Alimentar de Braga'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo obrigatório'
                    : null,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 16),

              // Descrição
              _buildLabel('Descrição *'),
              TextFormField(
                controller: _descricaoController,
                decoration:
                    _inputDecoration('Descreve o que fazem, como ajudar, etc.'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo obrigatório'
                    : null,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 16),

              // Localização
              _buildLabel('Localização (opcional)'),
              TextFormField(
                controller: _localizacaoController,
                decoration: _inputDecoration('Cidade, morada ou região'),
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 16),

              // Website
              _buildLabel('Website (opcional)'),
              TextFormField(
                controller: _websiteController,
                decoration: _inputDecoration('https://...'),
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final url = value.trim();
                  if (!RegExp(r'^https?:\/\/.+\..+').hasMatch(url)) {
                    return 'URL inválido. Deve começar com http:// ou https://';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Imagem
              _buildLabel('Foto (opcional)'),
              const SizedBox(height: 8),
              _buildImagePicker(),

              const SizedBox(height: 32),

              // Botão submeter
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
                          'Enviar Sugestão',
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

  Widget _buildImagePicker() {
    if (_imagemFile != null) {
      return Stack(
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 280),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _imagemFile!,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: _removeImage,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, size: 32, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
            const SizedBox(height: 8),
            Text('Adicionar foto',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
