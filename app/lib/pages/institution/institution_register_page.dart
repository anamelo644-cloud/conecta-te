// lib/pages/institution/institution_register_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../main.dart';

class InstitutionRegisterPage extends StatefulWidget {
  const InstitutionRegisterPage({super.key});

  @override
  State<InstitutionRegisterPage> createState() => _InstitutionRegisterPageState();
}

class _InstitutionRegisterPageState extends State<InstitutionRegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Keys para scroll automático aos campos com erro
  final _tipoKey = GlobalKey();
  final _areasKey = GlobalKey();

  // Controllers
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _nomeResponsavelController = TextEditingController();
  final _emailResponsavelController = TextEditingController();
  final _telefoneResponsavelController = TextEditingController();
  final _nifController = TextEditingController();
  final _moradaController = TextEditingController();
  final _websiteController = TextEditingController();
  final _tipoOutroController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _selectedTipo;
  final Set<String> _selectedAreas = {};

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Tipos de instituição
  final List<Map<String, String>> _tiposInstituicao = [
    {'value': 'ong', 'label': 'ONG'},
    {'value': 'associacao', 'label': 'Associação'},
    {'value': 'ipss', 'label': 'IPSS'},
    {'value': 'junta', 'label': 'Junta de Freguesia'},
    {'value': 'fundacao', 'label': 'Fundação'},
    {'value': 'informal', 'label': 'Grupo Informal'},
    {'value': 'empresa', 'label': 'Empresa'},
    {'value': 'outro', 'label': 'Outro'},
  ];

  // Áreas de atuação
  final List<String> _areasAtuacao = [
    'Ambiente',
    'Apoio Social',
    'Saúde',
    'Educação',
    'Cultura',
    'Desporto',
    'Direitos Humanos',
    'Proteção Animal',
    'Alimentação',
    'Idosos',
    'Crianças e Jovens',
    'Pessoas com Deficiência',
    'Sem-Abrigo',
    'Outro',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scrollController.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _telefoneController.dispose();
    _descricaoController.dispose();
    _nomeResponsavelController.dispose();
    _emailResponsavelController.dispose();
    _telefoneResponsavelController.dispose();
    _nifController.dispose();
    _moradaController.dispose();
    _websiteController.dispose();
    _tipoOutroController.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedTipo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecione o tipo de instituição'),
          backgroundColor: Colors.red,
        ),
      );
      _scrollToKey(_tipoKey);
      return;
    }

    if (_selectedAreas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecione pelo menos uma área de atuação'),
          backgroundColor: Colors.red,
        ),
      );
      _scrollToKey(_areasKey);
      return;
    }

    final provider = Provider.of<InstitutionProvider>(context, listen: false);

    final success = await provider.register(
      nome: _nomeController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      telefone: _telefoneController.text.trim(),
      descricao: _descricaoController.text.trim(),
      tipoInstituicao: _selectedTipo == 'outro' && _tipoOutroController.text.trim().isNotEmpty
          ? _tipoOutroController.text.trim()
          : _selectedTipo!,
      areasAtuacao: _selectedAreas.toList(),
      nomeResponsavel: _nomeResponsavelController.text.trim(),
      emailResponsavel: _emailResponsavelController.text.trim().isNotEmpty ? _emailResponsavelController.text.trim() : null,
      telefoneResponsavel: _telefoneResponsavelController.text.trim().isNotEmpty ? _telefoneResponsavelController.text.trim() : null,
      nif: _nifController.text.trim().isNotEmpty ? _nifController.text.trim() : null,
      morada: _moradaController.text.trim().isNotEmpty ? _moradaController.text.trim() : null,
      website: _websiteController.text.trim().isNotEmpty ? _websiteController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Palette.green1,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.check_circle, color: Palette.green7, size: 28),
              ),
              const SizedBox(width: 12),
              const Flexible(child: Text('Registo Submetido')),
            ],
          ),
          content: const Text(
            'O seu registo foi submetido com sucesso!\n\n'
            'Aguarde a aprovação do administrador para poder aceder à sua conta.\n\n'
            'Receberá uma notificação quando a sua conta for aprovada.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.green7,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Entendido', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(provider.errorMessage ?? 'Erro ao registar'),
              ),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.light,
        primaryColor: Palette.green7,
        scaffoldBackgroundColor: Colors.white,
        cardColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.green7,
          brightness: Brightness.light,
          primary: Palette.green7,
          secondary: Palette.green5,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Palette.green7.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.green7, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Palette.green7,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: Palette.green1,
          selectedColor: Palette.green3,
          labelStyle: const TextStyle(color: Colors.black87),
          secondaryLabelStyle: const TextStyle(color: Palette.green8),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        useMaterial3: true,
      ),
      child: Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Palette.green7,
              Palette.green5,
              Palette.green3,
              Colors.white,
            ],
            stops: const [0.0, 0.3, 0.6, 0.9],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Botao voltar
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Icone da instituicao
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.business,
                          size: 45,
                          color: Palette.green7,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Titulo
                      const Text(
                        'Registar Instituição',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.0,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(0, 2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Subtitulo
                      const Text(
                        'Junte a sua instituição à comunidade Conecta-te',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(0, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Card branco com formulario
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info Box
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Palette.green1,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Palette.green7.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Palette.green7, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'O registo requer aprovação do administrador. Receberá uma notificação.',
                                      style: TextStyle(color: Palette.green8, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // === DADOS DA INSTITUICAO ===
                            _buildSectionTitle('Dados da Instituição', Icons.business),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _nomeController,
                              label: 'Nome da Instituição',
                              hint: 'Ex: Cruz Vermelha Portuguesa',
                              icon: Icons.business,
                              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'email@instituicao.org',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v!.isEmpty) return 'Campo obrigatório';
                                if (!v.contains('@')) return 'Email inválido';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: 'Mínimo 6 caracteres',
                              icon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: Palette.green7,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) {
                                if (v!.isEmpty) return 'Campo obrigatório';
                                if (v.length < 6) return 'Mínimo 6 caracteres';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _confirmPasswordController,
                              label: 'Confirmar Password',
                              hint: 'Repita a palavra-passe',
                              icon: Icons.lock_outline,
                              obscureText: _obscureConfirmPassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: Palette.green7,
                                ),
                                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Campo obrigatório';
                                if (v != _passwordController.text) return 'As palavras-passe não coincidem';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _telefoneController,
                              label: 'Telefone',
                              hint: '912 345 678',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              maxLength: 13,
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Campo obrigatório';
                                if (v.length < 9 || v.length > 12) {
                                  return 'Número inválido (9 a 12 dígitos)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _descricaoController,
                              label: 'Descrição',
                              hint: 'Descreva a missão e atividades...',
                              icon: Icons.description_outlined,
                              maxLines: 3,
                              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
                            ),
                            const SizedBox(height: 24),

                            // === TIPO DE INSTITUICAO ===
                            _buildSectionTitle('Tipo de Instituição', Icons.category_outlined),
                            const SizedBox(height: 12),

                            DropdownButtonFormField<String>(
                              key: _tipoKey,
                              value: _selectedTipo,
                              isExpanded: true,
                              dropdownColor: Colors.white,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Palette.green1,
                                hintText: 'Selecione o tipo',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Palette.green7, width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                              items: _tiposInstituicao.map((tipo) {
                                return DropdownMenuItem(
                                  value: tipo['value'],
                                  child: Text(tipo['label']!),
                                );
                              }).toList(),
                              onChanged: (value) => setState(() {
                                _selectedTipo = value;
                                if (value != 'outro') _tipoOutroController.clear();
                              }),
                              validator: (v) => v == null ? 'Campo obrigatório' : null,
                            ),
                            if (_selectedTipo == 'outro') ...[
                              const SizedBox(height: 12),
                              _buildTextField(
                                controller: _tipoOutroController,
                                label: 'Escreva o Tipo',
                                hint: 'Ex: Cooperativa, Movimento Social...',
                                icon: Icons.edit_outlined,
                                validator: (v) {
                                  if (_selectedTipo == 'outro' && (v == null || v.isEmpty)) {
                                    return 'Indique o tipo de instituição';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 24),

                            // === AREAS DE ATUACAO ===
                            _buildSectionTitle('Áreas de Atuação', Icons.volunteer_activism),
                            const SizedBox(height: 12),

                            Wrap(
                              key: _areasKey,
                              spacing: 8,
                              runSpacing: 8,
                              children: _areasAtuacao.map((area) {
                                final isSelected = _selectedAreas.contains(area);
                                return FilterChip(
                                  label: Text(area),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedAreas.add(area);
                                      } else {
                                        _selectedAreas.remove(area);
                                      }
                                    });
                                  },
                                  selectedColor: Palette.green3,
                                  checkmarkColor: Palette.green7,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Palette.green8 : Colors.black87,
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 24),

                            // === RESPONSAVEL ===
                            _buildSectionTitle('Responsável', Icons.person_outline),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _nomeResponsavelController,
                              label: 'Nome do Responsável',
                              hint: 'Nome completo',
                              icon: Icons.person_outline,
                              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _emailResponsavelController,
                              label: 'Email do Responsável (opcional)',
                              hint: 'email@exemplo.com',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                if (!v.contains('@')) return 'Email inválido';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _telefoneResponsavelController,
                              label: 'Telefone do Responsável (opcional)',
                              hint: '912 345 678',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              maxLength: 13,
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                if (v.length < 9 || v.length > 12) {
                                  return 'Número inválido (9 a 12 dígitos)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // === DADOS OPCIONAIS ===
                            _buildSectionTitle('Dados Opcionais', Icons.more_horiz),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _nifController,
                              label: 'NIF/NIPC (opcional)',
                              hint: '123456789',
                              icon: Icons.numbers,
                              keyboardType: TextInputType.number,
                              maxLength: 9,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                if (v.length != 9) {
                                  return 'NIF/NIPC deve ter 9 dígitos';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _moradaController,
                              label: 'Morada (opcional)',
                              hint: 'Rua, número, cidade',
                              icon: Icons.location_on_outlined,
                            ),
                            const SizedBox(height: 16),

                            _buildTextField(
                              controller: _websiteController,
                              label: 'Website (opcional)',
                              hint: 'https://www.exemplo.org',
                              icon: Icons.language,
                              keyboardType: TextInputType.url,
                              validator: _validateUrl,
                            ),
                            const SizedBox(height: 28),

                            // === BOTAO REGISTAR ===
                            Consumer<InstitutionProvider>(
                              builder: (context, provider, _) {
                                return SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: provider.isLoading ? null : _handleRegister,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Palette.green7,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 2,
                                    ),
                                    child: provider.isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : const Text(
                                            'Submeter Registo',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Link para login
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Já tem conta? ',
                              style: TextStyle(color: Colors.black87, fontSize: 15),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Faça login',
                                style: TextStyle(
                                  color: Palette.green7,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Palette.green7, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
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
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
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
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Palette.green7),
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Palette.green1,
      ),
      validator: validator,
    );
  }
}
