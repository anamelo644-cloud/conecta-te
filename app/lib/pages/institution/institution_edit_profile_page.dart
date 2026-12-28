// lib/pages/institution/institution_edit_profile_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../services/foto_service.dart';
import '../../main.dart';

class InstitutionEditProfilePage extends StatefulWidget {
  const InstitutionEditProfilePage({super.key});

  @override
  State<InstitutionEditProfilePage> createState() => _InstitutionEditProfilePageState();
}

class _InstitutionEditProfilePageState extends State<InstitutionEditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _moradaController = TextEditingController();
  final _websiteController = TextEditingController();
  final _nifController = TextEditingController();
  final _nomeResponsavelController = TextEditingController();
  final _emailResponsavelController = TextEditingController();
  final _telefoneResponsavelController = TextEditingController();

  File? _selectedLogo;
  String? _currentLogoUrl;
  bool _isLoading = false;
  bool _isUploadingLogo = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final institution = context.read<InstitutionProvider>().currentInstitution;
    if (institution != null) {
      _nomeController.text = institution.nome;
      _telefoneController.text = institution.telefone ?? '';
      _descricaoController.text = institution.descricao ?? '';
      _moradaController.text = institution.morada ?? '';
      _websiteController.text = institution.website ?? '';
      _nifController.text = institution.nif ?? '';
      _nomeResponsavelController.text = institution.nomeResponsavel;
      _emailResponsavelController.text = institution.emailResponsavel ?? '';
      _telefoneResponsavelController.text = institution.telefoneResponsavel ?? '';
      _currentLogoUrl = institution.logo;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _descricaoController.dispose();
    _moradaController.dispose();
    _websiteController.dispose();
    _nifController.dispose();
    _nomeResponsavelController.dispose();
    _emailResponsavelController.dispose();
    _telefoneResponsavelController.dispose();
    super.dispose();
  }

  void _showLogoPickerSheet() {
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
                'Alterar Logo',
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
                    setState(() => _selectedLogo = file);
                  }
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Palette.green1,
                  child: Icon(Icons.camera_alt, color: Palette.green7),
                ),
                title: const Text('Câmara'),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final file = await FotoService.tirarFoto();
                    if (file != null && mounted) {
                      setState(() => _selectedLogo = file);
                    }
                  } catch (e) { /* câmara cancelada ou erro de permissão */ }
                },
              ),
              if (_currentLogoUrl != null || _selectedLogo != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(Icons.delete, color: Colors.red),
                  ),
                  title: const Text('Remover logo'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _selectedLogo = null;
                      _currentLogoUrl = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? logoUrl = _currentLogoUrl;

      // Upload do novo logo se selecionado
      if (_selectedLogo != null) {
        setState(() => _isUploadingLogo = true);
        final uploadedUrl = await FotoService.uploadContentImage(_selectedLogo!);
        if (!mounted) return;
        setState(() => _isUploadingLogo = false);

        if (uploadedUrl != null) {
          logoUrl = uploadedUrl;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erro ao enviar logo. Tente novamente.'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      final provider = context.read<InstitutionProvider>();
      final dados = <String, dynamic>{
        'nome': _nomeController.text.trim(),
        'telefone': _telefoneController.text.trim(),
        'descricao': _descricaoController.text.trim(),
        'morada': _moradaController.text.trim(),
        'website': _websiteController.text.trim(),
        'nif': _nifController.text.trim(),
        'nome_responsavel': _nomeResponsavelController.text.trim(),
        'email_responsavel': _emailResponsavelController.text.trim(),
        'telefone_responsavel': _telefoneResponsavelController.text.trim(),
        if (logoUrl != null) 'logo': logoUrl,
      };

      final success = await provider.updateProfile(dados);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erro ao atualizar perfil'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isUploadingLogo = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              GestureDetector(
                onTap: _showLogoPickerSheet,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceSoft : Palette.green1,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: _isUploadingLogo
                            ? const Center(child: CircularProgressIndicator(color: Colors.white))
                            : _selectedLogo != null
                                ? Image.file(_selectedLogo!, fit: BoxFit.cover)
                                : _currentLogoUrl != null && _currentLogoUrl!.isNotEmpty
                                    ? Image.network(
                                        _currentLogoUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(
                                          Icons.business,
                                          size: 40,
                                          color: Palette.green7,
                                        ),
                                      )
                                    : const Icon(Icons.business, size: 40, color: Palette.green7),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Palette.green7,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Toque para alterar',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12),
              ),
              const SizedBox(height: 24),

              // Dados da Instituicao
              _buildSectionLabel('Dados da Instituição'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _nomeController,
                label: 'Nome da Instituição *',
                icon: Icons.business,
                validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _telefoneController,
                label: 'Telefone',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 13,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  if (v.length < 9 || v.length > 12) {
                    return 'Número inválido (9 a 12 dígitos)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _descricaoController,
                label: 'Descrição',
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _moradaController,
                label: 'Morada',
                icon: Icons.location_on,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _websiteController,
                label: 'Website',
                icon: Icons.language,
                keyboardType: TextInputType.url,
                validator: _validateUrl,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _nifController,
                label: 'NIF/NIPC',
                icon: Icons.badge,
                keyboardType: TextInputType.number,
                maxLength: 9,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  if (v.length != 9) {
                    return 'NIF/NIPC deve ter 9 dígitos';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Dados do Responsável
              _buildSectionLabel('Dados do Responsável'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _nomeResponsavelController,
                label: 'Nome do Responsável *',
                icon: Icons.person,
                validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _emailResponsavelController,
                label: 'Email do Responsável',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _telefoneResponsavelController,
                label: 'Telefone do Responsável',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 13,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  if (v.length < 9 || v.length > 12) {
                    return 'Número inválido (9 a 12 dígitos)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Botao Guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.green7,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Guardar Alterações',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Palette.green7,
        ),
      ),
    );
  }

  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) return null;
    final urlRegex = RegExp(r'^https?:\/\/.+\..+');
    if (!urlRegex.hasMatch(value)) {
      return 'URL inválido. Deve começar com http:// ou https://';
    }
    return null;
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Palette.green7),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceSoft : Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Palette.green7, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
      ),
    );
  }
}
